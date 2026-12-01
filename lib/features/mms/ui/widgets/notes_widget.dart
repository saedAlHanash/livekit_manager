import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/features/mms/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/mms/bloc/user_control_cubit/user_control_cubit.dart';
import 'package:livekit_manager/features/mms/ui/widgets/users/dynamic_user.dart';

import 'package:livekit_manager/core/widgets/my_card_widget.dart';
import 'package:livekit_manager/generated/l10n.dart';

class NotesWidget extends StatelessWidget {
  const NotesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MMSRoomCubit, MMSRoomInitial>(
      builder: (context, state) {
        return MyCardWidget(
          cardColor: AppColorManager.appBarColor,
          padding: EdgeInsets.all(15.0).r,
          child: Column(
            children: [
              DrawableText(
                text: S.of(context).notes,
                matchParent: true,
              ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.all(15.0).r,
                  itemCount: state.requestPermissions.length,
                  separatorBuilder: (context, i) => 10.0.verticalSpace,
                  itemBuilder: (context, i) {
                    final item = state.requestPermissions[i];

                    final p = state.getParticipantById(item.id);
                    switch (item.action) {
                      case MMSManagerActions.requestPermission:
                        return ListTile(
                          leading: UserImageOrName(
                            participant: p,
                            image: item.image,
                            name: item.name,
                            size: 30.0.r,
                          ),
                          title: DrawableText(text: '${item.name} ${S.of(context).requestedPermission}'),
                          subtitle: DrawableText(text: S.of(context).wantsToJoinOrGetPermission),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const ImageMultiType(url: Icons.check_circle, color: Colors.green),
                                onPressed: () {
                                  context.read<MMSRoomCubit>().answerPermissionRequest(item, accepted: true);
                                  context.read<MMSUserControlCubit>().allowToSpeak(item.id);
                                },
                              ),
                              IconButton(
                                icon: const ImageMultiType(url: Icons.cancel, color: Colors.red),
                                onPressed: () {
                                  context.read<MMSRoomCubit>().answerPermissionRequest(item, accepted: false);
                                },
                              ),
                            ],
                          ),
                        );

                      case MMSManagerActions.message:
                        return ListTile(
                          leading: UserImageOrName(
                            participant: p,
                            image: item.image,
                            name: item.name,
                            size: 30.0.r,
                          ),
                          title: DrawableText(text: item.name),
                          subtitle: DrawableText(text: item.message),
                          trailing: IconButton(
                            onPressed: () {
                              context.read<MMSRoomCubit>().deleteFromCache(item.id);
                            },
                            icon: ImageMultiType(url: Icons.delete_outline_rounded),
                          ),
                        );

                      // Not listed in this console (same as before).
                      case MMSManagerActions.requestToDisconnect:
                      case MMSManagerActions.changeScreen:
                        return 0.0.verticalSpace;
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
