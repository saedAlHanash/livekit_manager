import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/features/mms/ui/widgets/users/dynamic_user.dart';

import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/features/mms/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/mms/ui/widgets/controllers.dart';
import 'package:livekit_manager/features/mms/ui/widgets/participant_status.dart';

class ItemUserSpeaker extends StatelessWidget {
  const ItemUserSpeaker({super.key, required this.participant});

  final Participant participant;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MMSRoomCubit, MMSRoomInitial>(
      builder: (context, state) {
        final isSelected = participant.identity == state.selectedParticipant?.identity;
        return Opacity(
          opacity: participant.isSuspend ? 0.6 : 1,
          child: Material(
            color: AppColorManager.cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0).r,
              side: BorderSide(color: isSelected ? AppColorManager.secondColor : Colors.transparent, width: 2.0),
            ),
            clipBehavior: .hardEdge,
            child: InkWell(
              onTap: () => selectParticipantFrom(context, participant),
              child: SizedBox(
                height: 120.0.h,
                child: Stack(
                  children: [
                    Center(child: UserImageOrName(participant: participant)),
                    PositionedDirectional(
                      top: 6.0.h,
                      end: 8.0.w,
                      child: ParticipantStatusIcons(participant: participant),
                    ),
                    if (!participant.userType.isManager)
                      PositionedDirectional(
                        top: 0,
                        start: 0,
                        child: ControllersDynamic(participant: participant, speaker: true),
                      ),
                    PositionedDirectional(
                      start: 0,
                      end: 0,
                      bottom: 0,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0).r,
                        color: Colors.black38,
                        child: DrawableText(
                          text: participant.displayName,
                          matchParent: true,
                          textAlign: .center,
                          maxLines: 1,
                          color: Colors.white,
                          size: 12.0.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
