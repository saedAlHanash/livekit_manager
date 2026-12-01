import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/core/widgets/my_button.dart';
import 'package:livekit_manager/core/widgets/my_text_form_widget.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/bloc/user_control_cubit/user_control_cubit.dart';
import 'package:livekit_manager/features/room/ui/pages/group_page.dart';
import 'package:livekit_manager/features/room/ui/pages/sharer_page.dart';
import 'package:livekit_manager/features/room/ui/pages/teacher_page.dart';
import 'package:livekit_manager/features/room/ui/room_status.dart';
import 'package:livekit_manager/generated/assets.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// Entry of the classroom routes (`/`, `/group`). Joins right away with the link's token;
/// without one it asks for the token first.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.link,
    required this.token,
    required this.page,
  });

  final String link;
  final String token;
  final PageType page;

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String token = '';

  RoomCubit get cubit => context.read<RoomCubit>();

  UserControlCubit get ucCubit => context.read<UserControlCubit>();

  final controller = TextEditingController();

  @override
  void initState() {
    token = widget.token;
    if (token.isNotEmpty) _connect();
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _connect() {
    cubit
      ..setUrl(widget.link)
      ..setToken(token)
      ..connect();
  }

  void _joinWithTypedToken() {
    final typed = controller.text.trim();
    if (typed.isEmpty) return;
    setState(() => token = typed);
    _connect();
  }

  Widget get _page => switch (widget.page) {
    PageType.group => const GroupPage(),
    PageType.sharer => const SharerPage(),
    PageType.teacher => const TeacherPage(),
    PageType.manager => throw UnimplementedError(),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<RoomCubit, RoomInitial>(
        listener: (context, state) {
          ucCubit.setLocalParticipant(state.result.localParticipant);
        },
        builder: (context, state) {
          if (token.isEmpty) {
            return _TokenForm(controller: controller, onJoin: _joinWithTypedToken);
          }
          return RoomStatus(videoCall: _page);
        },
      ),
    );
  }
}

class _TokenForm extends StatelessWidget {
  const _TokenForm({required this.controller, required this.onJoin});

  final TextEditingController controller;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440.0),
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(color: AppColorManager.appBarColor, borderRadius: BorderRadius.circular(16.0)),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            spacing: 16.0,
            children: [
              const ImageMultiType(url: Assets.iconsLogo, height: 56.0),
              DrawableText(text: s.liveSession, size: 18.0, fontWeight: .bold, textAlign: .center),
              DrawableText(
                text: s.enterSessionToken,
                size: 13.0,
                color: AppColorManager.grey,
                textAlign: .center,
              ),
              MyTextFormWidget(
                controller: controller,
                titleLabel: s.sessionToken,
                hint: s.sessionToken,
                maxLines: 1,
              ),
              ValueListenableBuilder(
                valueListenable: controller,
                builder: (context, value, _) => MyButton(
                  enable: value.text.trim().isNotEmpty,
                  onTap: onJoin,
                  text: s.join,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
