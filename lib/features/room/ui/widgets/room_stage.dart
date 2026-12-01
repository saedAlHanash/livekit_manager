import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:lk_assistant/core/extensions/extensions.dart';
import 'package:lk_assistant/core/strings/app_color_manager.dart';
import 'package:lk_assistant/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:lk_assistant/features/room/ui/widgets/users/dynamic_user.dart';
import 'package:lk_assistant/generated/l10n.dart';

/// Main view: the participant chosen by the moderator (or the first one with video).
class RoomStage extends StatelessWidget {
  const RoomStage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        final participant = state.selectedParticipant;

        return Container(
          decoration: BoxDecoration(color: AppColorManager.appBarColor, borderRadius: BorderRadius.circular(12.0)),
          clipBehavior: .hardEdge,
          child: participant == null
              ? const _WaitingForPresentation()
              : Stack(
                  children: [
                    Positioned.fill(
                      child: DynamicUser(key: ValueKey(participant.identity), participant: participant),
                    ),
                    PositionedDirectional(start: 12.0, bottom: 12.0, child: _NameLabel(name: participant.displayName)),
                  ],
                ),
        );
      },
    );
  }
}

class _WaitingForPresentation extends StatelessWidget {
  const _WaitingForPresentation();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: .min,
          spacing: 12.0,
          children: [
            ImageMultiType(url: Icons.co_present_outlined, width: 48.0, height: 48.0, color: AppColorManager.grey),
            DrawableText(
              text: S.of(context).waitingForPresentation,
              color: AppColorManager.grey,
              size: 15.0.spMin,
              textAlign: .center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NameLabel extends StatelessWidget {
  const _NameLabel({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260.0),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8.0)),
      child: DrawableText(text: name, color: Colors.white, size: 13.0.spMin, maxLines: 1),
    );
  }
}
