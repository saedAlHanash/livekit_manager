import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/util/exts.dart';
import 'package:livekit_manager/features/mms/bloc/user_control_cubit/user_control_cubit.dart';

import 'package:livekit_manager/core/widgets/my_button.dart';
import 'package:livekit_manager/generated/assets.dart';
import 'package:livekit_manager/generated/l10n.dart';
import 'package:livekit_manager/features/mms/bloc/room_cubit/room_cubit.dart';

class ControlsWidget extends StatelessWidget {
  const ControlsWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MMSUserControlCubit, MMSUserControlInitial>(
      builder: (context, cState) {
        return BlocBuilder<MMSRoomCubit, MMSRoomInitial>(
          builder: (context, state) {
            return Row(
              spacing: 12.0,
              mainAxisSize: MainAxisSize.min,
              children: [
                MyButton(
                  loading: cState.isRoomActionPending,
                  onTap: () async {
                    final ok = await context.showConfirmActionDialog(
                      title: S.of(context).suspendAll,
                      message: S.of(context).confirmSuspendAllMessage,
                      confirmText: S.of(context).suspendAll,
                    );
                    if (ok && context.mounted) context.read<MMSUserControlCubit>().suspendAll();
                  },
                  text: S.of(context).suspendAll,
                  color: AppColorManager.appBarColor,
                  icon: ImageMultiType(
                    height: 24.0.dg,
                    width: 24.0.dg,
                    url: Assets.imagesSilenceIcon,
                    color: AppColorManager.textColor,
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    final confirmed = await context.showDisconnectDialog();
                    if (confirmed == true && context.mounted) context.read<MMSRoomCubit>().disconnect();
                  },
                  icon: const ImageMultiType(url: Icons.call_end, color: Colors.red),
                  tooltip: S.of(context).disconnect,
                ),
              ],
            );
          },
        );
      },
    );
  }
}
