import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/util/my_style.dart';
import 'package:livekit_manager/core/widgets/my_button.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/generated/l10n.dart';
import 'package:m_cubit/m_cubit.dart';
import 'package:web/web.dart' as web;

/// Shows [videoCall] while connected. While reconnecting the class stays visible under a banner;
/// otherwise a status card is shown (connecting / session ended).
class RoomStatus extends StatelessWidget {
  const RoomStatus({super.key, required this.videoCall});

  final Widget videoCall;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        switch (state.result.connectionState) {
          case .disconnected:
            return state.loading ? const _StatusCard.connecting() : _EndSession(state: state);
          case .connecting:
            return const _StatusCard.connecting();
          case .reconnecting:
            return Stack(
              children: [
                Positioned.fill(child: AbsorbPointer(child: videoCall)),
                const PositionedDirectional(top: 12.0, start: 12.0, end: 12.0, child: ReconnectingBanner()),
              ],
            );
          case .connected:
            return videoCall;
        }
      },
    );
  }
}

/// Non-blocking "reconnecting" strip shown over the class.
class ReconnectingBanner extends StatelessWidget {
  const ReconnectingBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: AppColorManager.ampere,
        borderRadius: BorderRadius.circular(24.0),
        elevation: 4.0,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: DrawableText(
            text: S.of(context).reconnecting,
            color: Colors.black,
            size: 13.0,
            drawablePadding: 10.0,
            drawableStart: SizedBox.square(dimension: 16.0, child: MyStyle.loadingWidget(color: Colors.black)),
          ),
        ),
      ),
    );
  }
}

class _EndSession extends StatelessWidget {
  const _EndSession({required this.state});

  final RoomInitial state;

  String? _reason(S s) => switch (state.disconnectReason) {
    null || DisconnectReason.clientInitiated => null,
    DisconnectReason.participantRemoved => s.reasonRemoved,
    DisconnectReason.roomDeleted => s.reasonRoomClosed,
    DisconnectReason.duplicateIdentity => s.reasonDuplicate,
    _ => s.reasonConnectionLost,
  };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final failed = state.statuses == CubitStatuses.error;

    return _StatusCard(
      icon: failed ? Icons.wifi_off_rounded : Icons.check_circle_outline,
      iconColor: failed ? AppColorManager.red : AppColorManager.secondColor,
      title: failed ? s.connectFailed : s.sessionEndedThankYou,
      subtitle: failed ? null : _reason(s),
      // Same as before: reloading the page joins again with the link's token.
      action: MyButton(onTap: () => web.window.location.reload(), text: s.rejoin, width: 220.0),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.icon, required this.iconColor, required this.title, this.subtitle, this.action})
    : loading = false;

  const _StatusCard.connecting()
    : icon = null,
      iconColor = null,
      title = null,
      subtitle = null,
      action = null,
      loading = true;

  final IconData? icon;
  final Color? iconColor;
  final String? title;
  final String? subtitle;
  final Widget? action;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420.0),
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(color: AppColorManager.appBarColor, borderRadius: BorderRadius.circular(16.0)),
          child: Column(
            mainAxisSize: .min,
            spacing: 14.0,
            children: [
              if (loading)
                SizedBox.square(dimension: 40.0, child: MyStyle.loadingWidget())
              else
                ImageMultiType(url: icon, color: iconColor, width: 48.0, height: 48.0),
              DrawableText(
                text: title ?? S.of(context).connectingJustAMoment,
                size: 16.0,
                fontWeight: .bold,
                textAlign: .center,
              ),
              if (subtitle != null)
                DrawableText(text: subtitle!, size: 13.0, color: AppColorManager.grey, textAlign: .center),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}
