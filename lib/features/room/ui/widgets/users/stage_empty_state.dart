import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// Shown on the stage while nobody else is in the room.
class StageEmptyState extends StatelessWidget {
  const StageEmptyState({super.key, this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: .min,
          spacing: 12.0,
          children: [
            ImageMultiType(url: Icons.groups_outlined, width: 56.0, height: 56.0, color: AppColorManager.grey),
            DrawableText(
              text: text ?? S.of(context).waitingForStudents,
              color: AppColorManager.grey,
              size: 15.0,
              textAlign: .center,
            ),
          ],
        ),
      ),
    );
  }
}
