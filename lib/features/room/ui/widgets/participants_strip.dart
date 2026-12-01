import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:lk_assistant/core/extensions/extensions.dart';
import 'package:lk_assistant/core/strings/app_color_manager.dart';
import 'package:lk_assistant/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:lk_assistant/features/room/ui/widgets/users/dynamic_user.dart';

/// The other participants with video. Tapping one shows it on the stage.
class ParticipantsStrip extends StatelessWidget {
  const ParticipantsStrip({super.key, this.axis = Axis.horizontal});

  final Axis axis;

  static const tileHeight = 100.0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        final others = state.participantTracksWithoutSelected;

        return ListView.separated(
          scrollDirection: axis,
          itemCount: others.length,
          separatorBuilder: (_, _) => const SizedBox.square(dimension: 8.0),
          itemBuilder: (context, i) =>
              _ParticipantTile(participant: others[i], width: axis == Axis.horizontal ? 160.0 : null),
        );
      },
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({required this.participant, this.width});

  final Participant participant;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: participant.displayName,
      waitDuration: const Duration(seconds: 1),
      child: SizedBox(
        width: width,
        height: ParticipantsStrip.tileHeight,
        child: Material(
          color: AppColorManager.appBarColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
            side: BorderSide(color: AppColorManager.mainColor.withValues(alpha: 0.5)),
          ),
          clipBehavior: .antiAlias,
          child: InkWell(
            onTap: () => context.read<RoomCubit>().selectParticipant(participant.identity),
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: DynamicUser(
                      key: ValueKey(participant.identity),
                      participant: participant,
                      fit: VideoViewFit.cover,
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: 0,
                  child: Container(
                    color: Colors.black45,
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                    child: DrawableText(
                      text: participant.displayName,
                      color: Colors.white,
                      size: 11.0.spMin,
                      maxLines: 1,
                      matchParent: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
