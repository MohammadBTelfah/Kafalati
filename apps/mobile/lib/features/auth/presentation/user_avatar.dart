import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../data/auth_providers.dart';
import '../domain/session.dart';

/// The user's photo. Loaded again only when its version changes; offline there is none yet.
final userPhotoProvider = FutureProvider.autoDispose.family<Uint8List, String>(
  (ref, version) => ref.watch(profileApiProvider).photo(),
  retry: (_, _) => null,
);

/// A round photo, or a letter or an icon while there is none.
class Avatar extends StatelessWidget {
  const Avatar({required this.size, this.photo, this.name, super.key});

  final double size;
  final Uint8List? photo;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final initial = name?.characters.firstOrNull;
    final fallback = Center(
      child: initial == null
          ? Icon(
              Icons.add_a_photo_outlined,
              size: size * 0.36,
              color: colors.primary,
            )
          : Text(
              initial,
              textScaler: TextScaler.noScaling,
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: colors.primary,
                fontSize: size * 0.45,
                height: 1.2,
              ),
            ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.surface,
          border: Border.all(color: colors.border),
        ),
        child: switch (photo) {
          null => fallback,
          final photo => Image.memory(
            photo,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
            errorBuilder: (_, _, _) => fallback,
          ),
        },
      ),
    );
  }
}

/// The signed-in user's own avatar.
class UserAvatar extends ConsumerWidget {
  const UserAvatar({required this.user, required this.size, super.key});

  final User user;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = user.photoVersion;
    final photo = version == null
        ? null
        : ref.watch(userPhotoProvider(version)).value;
    return Avatar(photo: photo, name: user.fullName, size: size);
  }
}
