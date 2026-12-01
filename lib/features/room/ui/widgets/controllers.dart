import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/core/util/exts.dart';
import 'package:livekit_manager/core/widgets/menu_widget.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/bloc/user_control_cubit/user_control_cubit.dart';
import 'package:livekit_manager/features/room/data/request/setting_message.dart';
import 'package:livekit_manager/generated/assets.dart';
import 'package:livekit_manager/generated/l10n.dart';
import 'package:livekit_manager/services/signal_r/bloc/signal_r_cubit/signal_r_cubit.dart';

/// Sends the applause (achievement) message for [participant]. Same payload as before.
void sendApplause(BuildContext context, Participant participant) {
  final m = LkMessage(
    action: ManagerActions.achievement,
    metadata: {
      'name': participant.name,
      if (participant.image.isNotEmpty) 'image': participant.image,
      'id': participant.identity,
    },
  );

  context.read<RoomCubit>().state.result.localParticipant?.publishData(m.toBytes);
}

/// The whiteboard hub only exists on the whiteboard route. Returns null elsewhere
/// (the old card read it unconditionally and crashed on the classroom page).
SignalRCubit? maybeSignalR(BuildContext context) {
  try {
    return context.read<SignalRCubit>();
  } catch (_) {
    return null;
  }
}

/// "⋯" menu on a student card: every teacher action on that student in one place.
/// Each item calls the same cubit method as before.
class ParticipantActionsMenu extends StatelessWidget {
  const ParticipantActionsMenu({super.key, required this.participant});

  final Participant participant;

  Future<void> _confirmKick(BuildContext context, {required bool block}) async {
    final s = S.of(context);
    final control = context.read<UserControlCubit>();
    final name = participant.displayName;
    final confirmed = await context.showConfirmActionDialog(
      title: block ? s.disconnectAndBan : s.disconnect,
      message: block ? s.confirmBanMessage(name) : s.confirmKickMessage(name),
      confirmText: block ? s.disconnectAndBan : s.disconnect,
    );
    if (confirmed) await control.kick(participant.identity, block: block);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocBuilder<UserControlCubit, UserControlInitial>(
      buildWhen: (p, c) => p.isPending(participant.identity) != c.isPending(participant.identity),
      builder: (context, cState) {
        final control = context.read<UserControlCubit>();
        final room = context.read<RoomCubit>();
        final signalR = maybeSignalR(context);
        final whiteboardAllowed = room.state.whiteboardAllowedUsers.contains(participant.identity);
        final permissions = participant.permissions;

        return DynamicPopupMenu(
          icon: Icons.more_vert_rounded,
          loading: cState.isPending(participant.identity),
          items: [
            PopupMenuItemModel(
              label: s.chooseToSpeak,
              icon: Icons.record_voice_over_outlined,
              onTap: () => room.choseUser(participant.identity),
            ),
            PopupMenuItemModel(
              label: s.applauseForStudent,
              icon: Icons.waving_hand,
              onTap: () => sendApplause(context, participant),
            ),
            if (signalR != null)
              PopupMenuItemModel(
                label: whiteboardAllowed ? s.revokeWhiteboard : s.grantWhiteboard,
                icon: whiteboardAllowed ? Icons.gesture : Icons.gesture_outlined,
                onTap: () => room.toggleWhiteboardPermission(participant.identity, !whiteboardAllowed, signalR),
              ),
            PopupMenuItemModel(
              label: participant.isAudioEnabled ? s.stopListening : s.startListening,
              icon: participant.isAudioEnabled ? Icons.volume_off : Icons.volume_up,
              onTap: () => control.toggleRemoteUserAudio([participant]),
            ),
            if (!participant.isMuted)
              PopupMenuItemModel(
                label: s.mute,
                icon: Icons.mic_off,
                onTap: () => control.mute(participant.identity),
              ),
            if (participant.isCameraEnabled())
              PopupMenuItemModel(
                label: s.stopCamera,
                icon: Icons.videocam_off_outlined,
                onTap: () => control.stopCamera(participant.identity),
              ),
            if (participant.isScreenShareEnabled())
              PopupMenuItemModel(
                label: s.stopShareScreen,
                icon: Icons.stop_screen_share_outlined,
                onTap: () => control.stopScreenShare(participant.identity),
              ),
            PopupMenuItemModel(
              label: permissions.isSilence ? s.grantPermissions : s.revokePermissions,
              icon: ImageMultiType(
                url: permissions.isSilence ? Assets.imagesSpeak : Assets.imagesSilenceIcon,
                color: Colors.white,
                width: 20.0,
                height: 20.0,
              ),
              onTap: () => permissions.isSilence
                  ? control.grant(participant, ParticipantPermissionType.speak)
                  : control.revoke(participant, ParticipantPermissionType.speak),
            ),
            PopupMenuItemModel(
              label: participant.isSuspend ? s.resumeUser : s.suspendUser,
              icon: participant.isSuspend ? Icons.play_arrow : Icons.pause,
              onTap: () => participant.isSuspend
                  ? control.resume(participant.identity)
                  : control.suspend(participant.identity),
            ),
            PopupMenuItemModel(
              label: s.disconnect,
              icon: ImageMultiType(url: Icons.call_end, color: Colors.red),
              onTap: () => _confirmKick(context, block: false),
            ),
            PopupMenuItemModel(
              label: s.disconnectAndBan,
              icon: ImageMultiType(url: Icons.block, color: Colors.red),
              onTap: () => _confirmKick(context, block: true),
            ),
          ],
        );
      },
    );
  }
}
