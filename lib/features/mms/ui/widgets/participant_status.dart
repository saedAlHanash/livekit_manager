import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/features/mms/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// Mic / camera / screen-share state of a participant, always visible (on *and* off),
/// plus a "suspended" marker. Read-only: it never triggers an action.
class ParticipantStatusIcons extends StatelessWidget {
  const ParticipantStatusIcons({super.key, required this.participant, this.size = 18.0});

  final Participant participant;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final micOn = !participant.isMuted;
    final camOn = participant.isCameraEnabled();

    return Row(
      mainAxisSize: .min,
      spacing: 6.0.w,
      children: [
        if (participant.isSuspend)
          _StatusIcon(
            icon: Icons.pause_circle_outline,
            color: AppColorManager.ampere,
            tooltip: s.suspended,
            size: size,
          ),
        _StatusIcon(
          icon: micOn ? Icons.mic : Icons.mic_off,
          color: micOn ? AppColorManager.green : AppColorManager.red,
          tooltip: micOn ? s.micOn : s.micOff,
          size: size,
        ),
        _StatusIcon(
          icon: camOn ? Icons.videocam_outlined : Icons.videocam_off_outlined,
          color: camOn ? AppColorManager.green : AppColorManager.grey,
          tooltip: camOn ? s.cameraOn : s.cameraOff,
          size: size,
        ),
        if (participant.isScreenShareEnabled())
          _StatusIcon(
            icon: Icons.screen_share_outlined,
            color: AppColorManager.green,
            tooltip: s.sharingScreen,
            size: size,
          ),
      ],
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.icon, required this.color, required this.tooltip, required this.size});

  final IconData icon;
  final Color color;
  final String tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: ImageMultiType(url: icon, color: color, width: size.r, height: size.r),
    );
  }
}

/// Selects [participant] for the stage and closes the participants drawer when it is open (compact layout).
void selectParticipantFrom(BuildContext context, Participant participant) {
  context.read<MMSRoomCubit>().selectParticipant(participant.identity);
  final scaffold = Scaffold.maybeOf(context);
  if (scaffold != null && scaffold.isDrawerOpen) scaffold.closeDrawer();
}
