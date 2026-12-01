import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/generated/l10n.dart';

extension LKExampleExt on BuildContext {
  /// Short floating feedback message (replaces the old blocking error dialogs).
  void showFeedback(String text, {bool error = false, IconData? icon}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: .floating,
          width: 360.0,
          duration: const Duration(seconds: 3),
          backgroundColor: error ? AppColorManager.red : AppColorManager.mainColor,
          content: DrawableText(
            text: text,
            color: Colors.white,
            drawablePadding: 8.0.w,
            drawableStart: ImageMultiType(
              url: icon ?? (error ? Icons.error_outline : Icons.check_circle_outline),
              color: Colors.white,
              width: 20.0.r,
              height: 20.0.r,
            ),
          ),
        ),
      );
  }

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
