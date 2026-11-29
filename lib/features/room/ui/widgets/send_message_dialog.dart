import 'dart:convert';

import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/core/widgets/my_button.dart';
import 'package:livekit_manager/core/widgets/my_text_form_widget.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/bloc/user_control_cubit/user_control_cubit.dart';
import 'package:livekit_manager/features/room/data/request/message_request.dart';
import 'package:livekit_manager/features/room/data/request/setting_message.dart';
import 'package:livekit_manager/generated/l10n.dart';

class SendMessageDialog extends StatefulWidget {
  const SendMessageDialog({super.key});

  @override
  State<SendMessageDialog> createState() => _SendMessageDialogState();
}

class _SendMessageDialogState extends State<SendMessageDialog> {
  RoomCubit get roomC => context.read<RoomCubit>();

  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // Same payload shape as the other manager messages (see notes_widget.dart).
    final message = SettingMessage(
      action: ManagerActions.message,
      toUserType: LkUserType.user,
      metadata: {'name': '', 'message': text, 'id': ''},
    );

    context
      ..read<UserControlCubit>().sendMessage(
        MessageRequest(
          roomName: roomC.state.result.name ?? '',
          identities: [],
          data: jsonEncode(message),
        ),
      )
      ..pop();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520.0),
      child: Padding(
        padding: EdgeInsets.all(20.0).r,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DrawableText(
              text: S.of(context).writeMessageToGroup,
              fontWeight: FontWeight.bold,
              size: 18.0.sp,
              matchParent: true,
            ),
            20.0.verticalSpace,
            MyTextFormWidget(
              controller: _controller,
              maxLines: 5,
              hint: S.of(context).message,
              onChanged: (_) => setState(() {}),
            ),
            20.0.verticalSpace,
            Row(
              spacing: 20.0,
              children: [
                Expanded(
                  child: MyButton(
                    enable: _controller.text.trim().isNotEmpty,
                    onTap: _send,
                    text: S.of(context).send,
                    color: AppColorManager.appBarColor,
                    icon: ImageMultiType(
                      height: 24.0.dg,
                      width: 24.0.dg,
                      url: Icons.send,
                      color: AppColorManager.textColor,
                    ),
                  ),
                ),
                Expanded(
                  child: MyButton(
                    onTap: context.pop,
                    text: S.of(context).back,
                    color: AppColorManager.appBarColor,
                    icon: ImageMultiType(
                      height: 24.0.dg,
                      width: 24.0.dg,
                      url: Icons.cancel_outlined,
                      color: AppColorManager.textColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
