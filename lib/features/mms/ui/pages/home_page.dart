import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/generated/assets.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/core/widgets/my_button.dart';
import 'package:livekit_manager/core/widgets/my_text_form_widget.dart';
import 'package:livekit_manager/features/mms/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/mms/bloc/user_control_cubit/user_control_cubit.dart';
import 'package:livekit_manager/features/mms/ui/pages/room_page.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// Manager console entry (`/mms`): join card, then the console.
class MMSPage extends StatefulWidget {
  const MMSPage({
    super.key,
    required this.link,
    required this.token,
  });

  final String link;

  final String token;

  @override
  State<StatefulWidget> createState() => _MMSPageState();
}

class _MMSPageState extends State<MMSPage> {
  MMSRoomCubit get cubit => context.read<MMSRoomCubit>();

  MMSUserControlCubit get ucCubit => context.read<MMSUserControlCubit>();

  /// Typed session token, used when the link has none (same as before).
  var _typedToken = '';

  /// True once the room has been connected at least once (UI only: picks the join-screen message).
  bool _wasConnected = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MMSRoomCubit, MMSRoomInitial>(
      listener: (context, state) {
        ucCubit.setRoom(state.result);
        if (state.isConnect && !_wasConnected) setState(() => _wasConnected = true);
      },
      builder: (context, state) {
        // Keep the room on screen while LiveKit retries, instead of falling back to the join screen.
        if (state.isConnect || state.connectionState.isReconnecting) {
          return Column(
            children: [
              if (state.connectionState.isReconnecting) const _ReconnectingBanner(),
              const Expanded(child: MMSManagerPage()),
            ],
          );
        }

        return _JoinView(
          wasConnected: _wasConnected,
          loading: state.loading,
          failed: state.statuses == .error,
          linkHasToken: widget.token.isNotEmpty,
          onTokenChanged: (value) => setState(() => _typedToken = value),
          canJoin: widget.token.isNotEmpty || _typedToken.trim().isNotEmpty,
          serverHost: Uri.tryParse(widget.link)?.host ?? '',
          onJoin: () {
            cubit
              ..setUrl(widget.link)
              ..setToken(widget.token.isEmpty ? _typedToken.trim() : widget.token)
              ..connect();
          },
        );
      },
    );
  }
}

/// Join / session-ended screen. Pure UI: [onJoin] is the same connect call as before.
class _JoinView extends StatelessWidget {
  const _JoinView({
    required this.wasConnected,
    required this.loading,
    required this.failed,
    required this.linkHasToken,
    required this.onTokenChanged,
    required this.canJoin,
    required this.serverHost,
    required this.onJoin,
  });

  final bool wasConnected;
  final bool loading;
  final bool failed;
  final bool linkHasToken;
  final ValueChanged<String> onTokenChanged;
  final bool canJoin;
  final String serverHost;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    final (IconData icon, Color color, String text) status = switch (true) {
      _ when loading => (Icons.sync, AppColorManager.secondColor, s.connectingNow),
      _ when !linkHasToken && !wasConnected && !failed => (
        Icons.vpn_key_outlined,
        AppColorManager.secondColor,
        s.enterSessionToken,
      ),
      _ when failed => (Icons.error_outline, AppColorManager.red, s.connectFailed),
      _ when wasConnected => (Icons.info_outline, AppColorManager.ampere, s.sessionDisconnected),
      _ => (Icons.check_circle_outline, AppColorManager.green, s.readyToJoin),
    };

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.0).r,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 28.0, vertical: 32.0).r,
              decoration: BoxDecoration(
                color: AppColorManager.appBarColor,
                borderRadius: BorderRadius.circular(16.0).r,
              ),
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                spacing: 16.0.h,
                children: [
                  ImageMultiType(url: Assets.iconsLogo, height: 72.0.r, width: 72.0.r),
                  DrawableText(
                    text: s.managerConsole,
                    size: 20.0.spMin,
                    fontFamily: FontManager.bold.name,
                    textAlign: .center,
                    matchParent: true,
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0).r,
                    decoration: BoxDecoration(
                      color: status.$2.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10.0).r,
                      border: Border.all(color: status.$2.withValues(alpha: 0.4)),
                    ),
                    child: DrawableText(
                      text: status.$3,
                      matchParent: true,
                      drawablePadding: 10.0.w,
                      drawableStart: ImageMultiType(url: status.$1, color: status.$2, width: 20.0.r, height: 20.0.r),
                    ),
                  ),
                  if (!linkHasToken) MyTextFormWidget(hint: s.sessionToken, maxLines: 1, onChanged: onTokenChanged),
                  MyButton(
                    width: double.infinity,
                    height: 44.0.h,
                    loading: loading,
                    enable: canJoin,
                    onTap: onJoin,
                    text: wasConnected || failed ? s.rejoin : s.join,
                  ),
                  if (serverHost.isNotEmpty)
                    DrawableText(
                      text: s.serverLabel(serverHost),
                      size: 11.0.sp,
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
          padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 8.0.h),
          child: DrawableText(
            text: S.of(context).reconnecting,
            color: AppColorManager.black,
            matchParent: true,
            textAlign: TextAlign.center,
            drawablePadding: 10.0.w,
            drawableStart: SizedBox(
              width: 16.0.r,
              height: 16.0.r,
              child: const CircularProgressIndicator(strokeWidth: 2, color: AppColorManager.black),
            ),
          ),
        ),
      ),
    );
  }
}
