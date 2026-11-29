import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/generated/l10n.dart';

extension LKExampleExt on BuildContext {
  /// Confirmation for destructive actions. Returns true only when the user confirms.
  Future<bool> showConfirmActionDialog({
    required String title,
    required String message,
    required String confirmText,
  }) async {
    final result = await showDialog<bool>(
      context: this,
      builder: (ctx) => AlertDialog(
        title: DrawableText(text: title, fontWeight: .bold),
        content: DrawableText(text: message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: DrawableText(text: S.of(ctx).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: DrawableText(text: confirmText, color: AppColorManager.red),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<bool?> showDisconnectDialog() => showDialog<bool>(
    context: this,
    builder: (ctx) => AlertDialog(
      title: DrawableText(text: S.of(ctx).disconnect, fontWeight: .bold),
      content: DrawableText(text: S.of(ctx).disconnectConfirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: DrawableText(text: S.of(ctx).cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: DrawableText(text: S.of(ctx).disconnect, color: AppColorManager.red),
        ),
      ],
    ),
  );
}
