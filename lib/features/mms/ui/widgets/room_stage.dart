import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/features/mms/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/mms/ui/widgets/users/dynamic_user.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// Big view of the selected participant.
class RoomStage extends StatelessWidget {
  const RoomStage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MMSRoomCubit, MMSRoomInitial>(
      builder: (context, state) {
        final participant = state.selectedParticipant;

        return Container(
          decoration: BoxDecoration(
            color: AppColorManager.appBarColor,
            borderRadius: BorderRadius.circular(12.0).r,
          ),
          clipBehavior: .hardEdge,
          child: participant == null
              ? Center(
                  child: Column(
                    mainAxisSize: .min,
                    spacing: 12.0.h,
                    children: [
                      ImageMultiType(
                        url: Icons.person_search_outlined,
                        width: 48.0.r,
                        height: 48.0.r,
                        color: AppColorManager.grey,
                      ),
                      DrawableText(
                        text: S.of(context).selectParticipantToView,
                        color: AppColorManager.grey,
                        textAlign: .center,
                      ),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    Positioned.fill(
                      child: DynamicUser(key: ValueKey(participant.identity), participant: participant),
                    ),
                    PositionedDirectional(
                      start: 12.0.w,
                      bottom: 12.0.h,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0).r,
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8.0).r,
                        ),
                        child: DrawableText(
                          text: participant.displayName,
                          color: Colors.white,
                          size: 13.0.sp,
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
