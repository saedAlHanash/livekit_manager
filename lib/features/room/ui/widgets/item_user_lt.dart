import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/features/room/ui/widgets/controllers.dart';
import 'package:livekit_manager/features/room/ui/widgets/participant_status.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/dynamic_user.dart';

class ItemUserRemoteLT extends StatelessWidget {
  const ItemUserRemoteLT({super.key, required this.participant, required this.isSelected});

  final Participant participant;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: participant.isSuspend ? 0.5 : 1,
      child: Container(
        decoration: BoxDecoration(
          color: AppColorManager.cardColor,
          borderRadius: BorderRadius.circular(12.0).r,
          border: Border.all(
            color: isSelected ? AppColorManager.secondColor : Colors.transparent,
            width: 2.0,
          ),
        ),
        child: ListTile(
          onTap: () => selectParticipantFrom(context, participant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0).r),
          contentPadding: EdgeInsets.symmetric(horizontal: 5.0, vertical: 10.0).r,
          leading: ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(200),
            child: UserImageOrName(
              participant: participant,
              size: 40.0.dg,
            ),
          ),
          title: DrawableText(text: participant.displayName, maxLines: 1),
          subtitle: Padding(
            padding: EdgeInsets.only(top: 4.0.h),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ParticipantStatusIcons(participant: participant, size: 16.0),
            ),
          ),
          trailing: participant.userType.isUser ? ControllersDynamic(participant: participant) : null,
        ),
      ),
    );
  }
}
