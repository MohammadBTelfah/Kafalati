import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/session.dart';
import 'auth_controller.dart';
import 'auth_fields.dart';
import 'photo_sheet.dart';
import 'user_avatar.dart';

/// The user's picture. Tapping it adds, changes or removes the photo.
class AccountPhoto extends ConsumerStatefulWidget {
  const AccountPhoto({required this.user, super.key});

  final User user;

  @override
  ConsumerState<AccountPhoto> createState() => _AccountPhotoState();
}

class _AccountPhotoState extends ConsumerState<AccountPhoto> {
  static const _size = 112.0;

  bool _busy = false;

  Future<void> _change() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(authControllerProvider.notifier);
    final choice = await showPhotoSheet(
      context,
      ref,
      canRemove: widget.user.photoVersion != null,
    );
    if (choice == null || !mounted) return;
    setState(() => _busy = true);
    String message;
    try {
      if (choice.photo case final photo?) {
        await controller.setPhoto(photo);
        message = l10n.photoSaved;
      } else {
        await controller.removePhoto();
        message = l10n.photoRemoved;
      }
    } on ApiException catch (error) {
      message = apiErrorMessage(error, l10n);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: _busy ? null : _change,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                SizedBox.square(
                  dimension: _size,
                  child: _busy
                      ? const Center(child: CircularProgressIndicator())
                      : UserAvatar(user: widget.user, size: _size),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.user.photoVersion == null
                      ? l10n.photoAdd
                      : l10n.photoChange,
                  style: Theme.of(context).textTheme.labelLarge!
                      .copyWith(color: context.colors.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
