import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/app.dart';
import 'package:kafalati/core/database/app_database.dart';
import 'package:kafalati/core/media/photo_picker.dart';
import 'package:kafalati/core/network/api_config.dart';
import 'package:kafalati/core/storage/receipt_files.dart';
import 'package:kafalati/core/time/today.dart';
import 'package:kafalati/features/auth/domain/session.dart';
import 'package:kafalati/features/lock/data/authenticator.dart';
import 'package:kafalati/features/reminders/data/notification_gateway.dart';
import 'package:kafalati/features/settings/data/product_export.dart';
import 'package:kafalati/features/sync/presentation/sync_controller.dart';
import 'package:kafalati/features/welcome/presentation/splash_screen.dart';
import 'package:kafalati/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleState, Drawer;

import 'fake_server.dart';

const email = 'sara@example.com';
const password = 'correct horse battery';
const registration = Registration(
  fullName: 'سارة أحمد',
  phone: '+962790000000',
  email: email,
  password: password,
);

/// The smallest valid PNG, one pixel.
final photoBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class FakePhotoPicker implements PhotoPicker {
  bool denied = false;
  final sources = <PhotoSource>[];

  @override
  Future<void> deleteCopies() async {}

  @override
  Future<Uint8List?> pickReceipt(PhotoSource source) => pick(source);

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    sources.add(source);
    if (denied) throw const PhotoAccessException();
    return photoBytes;
  }
}

/// Files of the phone, in memory, because widget tests cannot wait for a real disk.
class FakeReceiptFiles implements ReceiptFiles {
  final files = <String, Uint8List>{};
  int _count = 0;

  @override
  Future<String> save(Uint8List image) async {
    final name = 'image-${++_count}';
    files[name] = image;
    return name;
  }

  @override
  Future<Uint8List?> read(String name) async => files[name];

  @override
  Future<void> deleteExcept(
    Set<String> used, {
    Duration olderThan = Duration.zero,
  }) async {
    if (olderThan == Duration.zero) {
      files.removeWhere((name, _) => !used.contains(name));
    }
  }
}

/// Records what would be scheduled on the phone.
class FakeNotifications implements NotificationGateway {
  bool allowed = false;

  /// What the user answers when the phone asks.
  bool answer = true;
  int questions = 0;
  int settingsOpened = 0;
  String? launchedFrom;
  late void Function(String) tap;
  List<ScheduledMessage> scheduled = [];

  @override
  Future<String?> start(void Function(String) onTap) async {
    tap = onTap;
    return launchedFrom;
  }

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    questions++;
    return allowed = answer;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Future<void> replaceAll(
    List<ScheduledMessage> messages, {
    required String channelName,
  }) async => scheduled = messages;

  @override
  Future<void> cancelAll() async => scheduled = [];
}

/// Answers the fingerprint question.
class FakeAuthenticator implements Authenticator {
  AuthResult answer = AuthResult.success;
  int questions = 0;

  @override
  Future<AuthResult> authenticate(AppLocalizations l10n) async {
    questions++;
    return answer;
  }
}

class FakeSharer implements FileSharer {
  String? name;
  Uint8List? bytes;

  @override
  Future<void> share(String name, Uint8List bytes, Rect origin) async {
    this.name = name;
    this.bytes = bytes;
  }

  @override
  Future<void> deleteCopies() async => bytes = null;
}

const userId = '7f9c0f5e-0d7a-4c39-9a53-3a1d3c1f9a10';

AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(
    NativeDatabase.memory(),
    // Otherwise closing leaves timers behind, which widget tests do not allow.
    closeStreamsSynchronously: true,
  ),
);

const _uploadUrl = 'https://images.test/upload';
const _imageUrl = 'https://images.test/image/';

/// An in-memory server that follows the same token rules as the real API.
class FakeApi implements HttpClientAdapter {
  final requests = <String>[];
  final picker = FakePhotoPicker();
  final notifications = FakeNotifications();
  final receipts = FakeReceiptFiles();
  final server = FakeServer();
  final authenticator = FakeAuthenticator();
  final sharer = FakeSharer();

  String fullName = 'سارة أحمد';
  String phone = '+962790000000';
  String currentPassword = password;
  bool accountDeleted = false;

  /// The next change reaches the server, but its answer is lost on the way back.
  bool loseAnswer = false;

  /// What the server reads from a receipt. Null means that reading is not available.
  Map<String, Object?>? scan;

  /// Makes the image server refuse the file.
  bool rejectReceipts = false;
  Map<String, Object?>? uploadHeaders;

  /// Set to share one phone between two runs of the app.
  AppDatabase? database;
  DateTime now = DateTime(2026, 12, 26, 9);
  bool offline = false;

  /// Makes only the photo upload fail.
  bool rejectPhotos = false;
  Map<Object?, Object?>? registered;
  Uint8List? photo;
  int _photoCount = 0;

  /// The tokens accepted at the moment. Null means the session has ended.
  int? _generation;

  Map<String, String> get _tokens => {
    'accessToken': 'access-$_generation',
    'refreshToken': 'refresh-$_generation',
  };

  /// A saved session, as an earlier run of the app would have left it.
  String savedSession() {
    _generation = 1;
    return jsonEncode(_authBody);
  }

  Map<String, Object?> get _user => {
    'id': userId,
    'email': email,
    'fullName': fullName,
    'phone': phone,
    'photoVersion': photo == null ? null : 'photo-$_photoCount',
    'createdAt': '2026-01-01T00:00:00.000Z',
  };

  Map<String, Object> get _authBody => {'user': _user, 'tokens': _tokens};

  /// Makes the current access token expire while its refresh token still works.
  bool accessExpired = false;
  void endSession() => _generation = null;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.path);
    if (options.path == _uploadUrl && !offline) {
      uploadHeaders = options.headers;
      return rejectReceipts ? _error(400, 'x') : _json(200, {'ok': true});
    }
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    if (options.path.startsWith(_imageUrl)) {
      final image = server.images[options.path.substring(_imageUrl.length)];
      return image == null
          ? _error(404, 'NOT_FOUND')
          : ResponseBody.fromBytes(image, 200);
    }
    final body = options.data is Map
        ? options.data as Map
        : const <String, Object>{};
    switch (options.path) {
      case '/v1/auth/login' when body['password'] != password:
        return _error(401, 'INVALID_CREDENTIALS');
      case '/v1/auth/register' when body['email'] == 'taken@example.com':
        return _error(409, 'EMAIL_TAKEN');
      case '/v1/auth/login' || '/v1/auth/register':
        if (options.path.endsWith('register')) registered = body;
        _generation = 1;
        return _json(200, _authBody);
      case '/v1/auth/refresh':
        final valid =
            _generation != null &&
            body['refreshToken'] == 'refresh-$_generation';
        if (!valid) {
          _generation = null;
          return _error(401, 'INVALID_REFRESH_TOKEN');
        }
        _generation = _generation! + 1;
        accessExpired = false;
        return _json(200, _tokens);
      case '/v1/auth/logout':
        _generation = null;
        return ResponseBody.fromString('', 204);
      default:
        final header = options.headers['Authorization'];
        final valid =
            _generation != null &&
            !accessExpired &&
            header == 'Bearer access-$_generation';
        if (!valid) return _error(401, 'UNAUTHENTICATED');
        return switch ((options.method, options.path)) {
          ('PATCH', '/v1/me') => _editUser(body),
          ('DELETE', '/v1/me') => _deleteUser(),
          ('POST', '/v1/auth/password') => _changePassword(body),
          (_, '/v1/me') => _json(200, _user),
          (_, '/v1/me/photo') => _photo(options),
          ('GET', '/v1/sync') => _json(
            200,
            server.pull(options.queryParameters['cursor'] as int),
          ),
          ('POST', '/v1/sync') => _push(options, body),
          ('POST', '/v1/receipts/link') => _json(200, {
            'url': '$_imageUrl${body['imageKey']}',
          }),
          ('POST', '/v1/uploads/sign') => _json(201, {
            'imageKey': server.newImage(photoBytes),
            'url': _uploadUrl,
            'fields': {'signature': 'abc'},
          }),
          ('POST', '/v1/receipts/scan') =>
            scan == null
                ? _error(503, 'OCR_UNAVAILABLE')
                : _json(200, {'sample': false, 'fields': scan}),
          _ => _json(200, {'ok': true}),
        };
    }
  }

  ResponseBody _editUser(Map<Object?, Object?> body) {
    fullName = body['fullName']! as String;
    phone = body['phone']! as String;
    return _json(200, _user);
  }

  ResponseBody _deleteUser() {
    accountDeleted = true;
    _generation = null;
    return ResponseBody.fromString('', 204);
  }

  ResponseBody _changePassword(Map<Object?, Object?> body) {
    if (body['currentPassword'] != currentPassword) {
      return _error(403, 'WRONG_PASSWORD');
    }
    currentPassword = body['newPassword']! as String;
    return ResponseBody.fromString('', 204);
  }

  ResponseBody _push(RequestOptions options, Map<Object?, Object?> body) {
    // Through JSON, like on the network.
    final sent = jsonDecode(jsonEncode(body)) as Map<String, dynamic>;
    final results = server.push((sent['operations'] as List).cast());
    if (loseAnswer) {
      loseAnswer = false;
      throw DioException.receiveTimeout(
        timeout: Duration.zero,
        requestOptions: options,
      );
    }
    return _json(200, {'results': results});
  }

  ResponseBody _photo(RequestOptions options) {
    switch (options.method) {
      case 'PUT' when rejectPhotos:
        return _error(500, 'INTERNAL_ERROR');
      case 'PUT':
        photo = options.data as Uint8List;
        _photoCount++;
        return _json(200, _user);
      case 'DELETE':
        photo = null;
        return ResponseBody.fromString('', 204);
      default:
        return photo == null
            ? _error(404, 'NOT_FOUND')
            : ResponseBody.fromBytes(photo!, 200);
    }
  }

  ResponseBody _error(int status, String code) => _json(status, {
    'error': {'code': code, 'message': code, 'details': null},
  });

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

ProviderContainer createContainer(
  FakeApi api, {
  Map<String, String> storage = const {},
}) {
  FlutterSecureStorage.setMockInitialValues({...storage});
  final container = ProviderContainer(
    overrides: [
      photoPickerProvider.overrideWithValue(api.picker),
      databaseProvider.overrideWith((ref) {
        final database = api.database ?? memoryDatabase();
        if (api.database == null) ref.onDispose(database.close);
        return database;
      }),
      receiptFilesProvider.overrideWithValue(api.receipts),
      // Tests try again themselves. A waiting timer would fail them.
      retryDelayProvider.overrideWithValue((_) => null),
      authenticatorProvider.overrideWithValue(api.authenticator),
      fileSharerProvider.overrideWithValue(api.sharer),
      notificationGatewayProvider.overrideWithValue(api.notifications),
      clockProvider.overrideWithValue(() => api.now),
      publicDioProvider.overrideWithValue(
        createDio('http://test')..httpClientAdapter = api,
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Runs the whole app on a small phone, the size where layouts break first.
Future<ProviderContainer> pumpApp(
  WidgetTester tester,
  FakeApi api, {
  Map<String, String> storage = const {},
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool waitForSplash = true,
}) async {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..platformBrightnessTestValue = brightness
    ..textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final container = createContainer(api, storage: storage);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const KafalatiApp()),
  );
  await tester.pumpAndSettle();
  if (waitForSplash) {
    await tester.pump(splashDuration);
    await tester.pumpAndSettle();
  }
  return container;
}

/// From the welcome page to the login or registration form.
Future<void> open(WidgetTester tester, String action) async {
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

/// Opens the side menu and taps one of its lines.
Future<void> chooseInMenu(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('القائمة'));
  await tester.pumpAndSettle();
  final line = find.descendant(
    of: find.byType(Drawer),
    matching: find.text(label),
  );
  await tester.ensureVisible(line);
  await tester.pumpAndSettle();
  await tester.tap(line);
  await tester.pumpAndSettle();
}

/// Leaves the app for [away] and comes back.
Future<void> leaveAndReturn(
  WidgetTester tester,
  FakeApi api, [
  Duration away = Duration.zero,
]) async {
  void go(AppLifecycleState state) =>
      tester.binding.handleAppLifecycleStateChanged(state);
  go(AppLifecycleState.inactive);
  go(AppLifecycleState.hidden);
  api.now = api.now.add(away);
  go(AppLifecycleState.inactive);
  go(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
}
