import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:lk_assistant/core/extensions/extensions.dart';
import 'package:lk_assistant/core/strings/app_color_manager.dart';
import 'package:lk_assistant/core/strings/enum_manager.dart';
import 'package:lk_assistant/core/widgets/my_button.dart';
import 'package:lk_assistant/core/widgets/my_text_form_widget.dart';
import 'package:lk_assistant/features/home/bloc/sharing_token_cubit/sharing_token_cubit.dart';
import 'package:lk_assistant/features/room/bloc/my_status_cubit/my_status_cubit.dart';
import 'package:lk_assistant/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:lk_assistant/features/room/bloc/user_control_cubit/user_control_cubit.dart';
import 'package:lk_assistant/features/room/ui/pages/room_page.dart';
import 'package:lk_assistant/generated/assets.dart';
import 'package:lk_assistant/generated/l10n.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.link, required this.token});

  /// LiveKit url from the page link (used when [token] is given in the link).
  final String link;

  /// Token from the page link. When empty the user joins with a session code instead.
  final String token;

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  RoomCubit get cubit => context.read<RoomCubit>();

  final _codeC = TextEditingController();

  /// True once the room has been connected at least once (UI only: picks the join-screen message).
  bool _wasConnected = false;

  @override
  void dispose() {
    _codeC.dispose();
    super.dispose();
  }

  /// Same join flow as before: a token from the link, or one fetched with the session code.
  void _onJoin() {
    if (widget.token.isNotEmpty) {
      _connect(token: widget.token, url: widget.link);
    } else {
      context.read<SharingTokenCubit>().getToken(_codeC.text.trim());
    }
  }

  Future<void> _connect({required String token, required String url}) async {
    cubit
      ..setToken(token)
      ..setUrl(url);

    await cubit.connect();

    if (mounted && cubit.state.isConnect) {
      context.read<MyStatusCubit>().fetchMyStatus(cubit.state.result.localParticipant?.identity ?? '');
    }
  }

  /// Re-applies the participant's last known permissions (from GetLatestState) after joining.
  void _restorePermissions(BuildContext context, MyStatusInitial sState) {
    final local = cubit.state.result.localParticipant;
    if (local?.userType == LkUserType.sharer) return;

    final control = context.read<UserControlCubit>();
    switch ((sState.result.state.canPublish, sState.result.state.canSubscribe)) {
      //suspended
      case (false, false):
        if (local?.permissions.isSuspend ?? true) return;
        control.suspend(local!.identity);
        break;
      //only listen
      case (false, true):
        if (local?.permissions.isSilence ?? true) return;
        control.revoke(local!, PermissionType.speak);
        break;
      //only speak
      case (true, false):
        break;
      //normal
      case (true, true):
        if (local?.permissions.isAll ?? true) return;
        control.grant(local!, PermissionType.both);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<MyStatusCubit, MyStatusInitial>(
          listenWhen: (p, c) => c.statuses.done,
          listener: _restorePermissions,
        ),
        BlocListener<SharingTokenCubit, SharingTokenInitial>(
          listenWhen: (p, c) => p.statuses != c.statuses && c.statuses.done,
          listener: (context, state) => _connect(token: state.result.token, url: state.result.url),
        ),
      ],
      child: BlocConsumer<RoomCubit, RoomInitial>(
        listenWhen: (_, c) => c.isConnect && !_wasConnected,
        listener: (context, state) => setState(() => _wasConnected = true),
        builder: (context, state) {
          // Keep the room on screen while LiveKit retries, instead of falling back to the join screen.
          if (state.isConnect || state.connectionState.isReconnecting) {
            return Column(
              children: [
                if (state.connectionState.isReconnecting) const _ReconnectingBanner(),
                const Expanded(child: RoomPage()),
              ],
            );
          }

          return BlocBuilder<SharingTokenCubit, SharingTokenInitial>(
            builder: (context, tokenState) {
              final status = switch (true) {
                _ when state.loading || tokenState.statuses.loading => _JoinStatus.connecting,
                _ when tokenState.statuses == .error => _JoinStatus.codeError,
                _ when state.statuses == .error => _JoinStatus.failed,
                _ when _wasConnected => _JoinStatus.disconnected,
                _ when widget.token.isNotEmpty => _JoinStatus.ready,
                _ => _JoinStatus.needCode,
              };

              return _JoinView(
                status: status,
                errorText: tokenState.error,
                needsCode: widget.token.isEmpty,
                codeController: _codeC,
                serverHost: widget.token.isNotEmpty ? Uri.tryParse(widget.link)?.host ?? '' : '',
                onCodeChanged: () => setState(() {}),
                onJoin: _onJoin,
              );
            },
          );
        },
      ),
    );
  }
}

enum _JoinStatus { connecting, codeError, failed, disconnected, ready, needCode }

/// Join / session-ended screen. Pure UI: [onJoin] runs the same join flow as before.
class _JoinView extends StatelessWidget {
  const _JoinView({
    required this.status,
    required this.errorText,
    required this.needsCode,
    required this.codeController,
    required this.serverHost,
    required this.onCodeChanged,
    required this.onJoin,
  });

  final _JoinStatus status;
  final String errorText;
  final bool needsCode;
  final TextEditingController codeController;
  final String serverHost;
  final VoidCallback onCodeChanged;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final loading = status == .connecting;

    final (IconData icon, Color color, String text) info = switch (status) {
      .connecting => (Icons.sync, AppColorManager.secondColor, s.connectingNow),
      .codeError => (Icons.error_outline, AppColorManager.red, errorText.isEmpty ? s.invalidSessionCode : errorText),
      .failed => (Icons.error_outline, AppColorManager.red, s.connectFailed),
      .disconnected => (Icons.info_outline, AppColorManager.ampere, s.sessionDisconnected),
      .ready => (Icons.check_circle_outline, AppColorManager.green, s.readyToJoin),
      .needCode => (Icons.vpn_key_outlined, AppColorManager.secondColor, s.enterSessionCode),
    };

    final canJoin = !needsCode || codeController.text.trim().isNotEmpty;
    final retry = status == .disconnected || status == .failed;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 32.0),
              decoration: BoxDecoration(color: AppColorManager.appBarColor, borderRadius: BorderRadius.circular(16.0)),
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                spacing: 16.0,
                children: [
                  const ImageMultiType(url: Assets.iconsLogo, height: 72.0, width: 72.0),
                  DrawableText(
                    text: s.liveSession,
                    size: 20.0.spMin,
                    fontFamily: FontManager.bold.name,
                    textAlign: .center,
                    matchParent: true,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                    decoration: BoxDecoration(
                      color: info.$2.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: info.$2.withValues(alpha: 0.4)),
                    ),
                    child: DrawableText(
                      text: info.$3,
                      matchParent: true,
                      drawablePadding: 10.0,
                      drawableStart: ImageMultiType(url: info.$1, color: info.$2, width: 20.0, height: 20.0),
                    ),
                  ),
                  if (needsCode)
                    MyTextFormWidget(
                      controller: codeController,
                      label: s.sessionCode,
                      enable: !loading,
                      onChanged: (_) => onCodeChanged(),
                    ),
                  MyButton(
                    width: double.infinity,
                    color: AppColorManager.mainColor,
                    loading: loading,
                    enable: canJoin,
                    onTap: onJoin,
                    text: retry ? s.rejoin : s.join,
                  ),
                  if (serverHost.isNotEmpty)
                    DrawableText(
                      text: s.serverLabel(serverHost),
                      size: 11.0.spMin,
                      color: AppColorManager.grey,
                      textAlign: .center,
                      matchParent: true,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReconnectingBanner extends StatelessWidget {
  const _ReconnectingBanner();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorManager.ampere,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: DrawableText(
            text: S.of(context).reconnecting,
            color: AppColorManager.black,
            matchParent: true,
            textAlign: TextAlign.center,
            drawablePadding: 10.0,
            drawableStart: const SizedBox(
              width: 16.0,
              height: 16.0,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColorManager.black),
            ),
          ),
        ),
      ),
    );
  }
}
