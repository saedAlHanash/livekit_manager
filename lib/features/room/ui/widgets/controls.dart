import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/core/widgets/call_controls.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/bloc/user_control_cubit/user_control_cubit.dart';
import 'package:livekit_manager/features/room/data/request/room_meta.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// Teacher / group call controls: media | class tools | end.
class ControlsWidget extends StatelessWidget {
  const ControlsWidget({
    super.key,
    this.compact = false,
    this.onToggleNotes,
    this.notesOpen = false,
    this.showClassTools = true,
  });

  /// Small screens / picture-in-picture: smaller buttons and only the essentials.
  final bool compact;

  /// Shows the notes button (when the notes panel is not always visible).
  final VoidCallback? onToggleNotes;
  final bool notesOpen;

  /// Choral mode and layout picker (the teacher page only).
  final bool showClassTools;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocBuilder<UserControlCubit, UserControlInitial>(
      builder: (context, cState) {
        return BlocBuilder<RoomCubit, RoomInitial>(
          builder: (context, state) {
            final control = context.read<UserControlCubit>();
            final room = state.result;
            final choral = room.isCoralMode;

            return CallControlsBar(
              children: [
                CallControlButton(
                  icon: cState.micEnabled ? Icons.mic : Icons.mic_off,
                  tooltip: cState.micEnabled ? s.turnOffMic : s.turnOnMic,
                  off: !cState.micEnabled,
                  compact: compact,
                  onTap: control.toggleLocalMic,
                ),
                CallControlButton(
                  icon: cState.cameraEnabled ? Icons.videocam_outlined : Icons.videocam_off_outlined,
                  tooltip: cState.cameraEnabled ? s.turnOffCamera : s.turnOnCamera,
                  off: !cState.cameraEnabled,
                  compact: compact,
                  onTap: control.toggleLocalCamera,
                ),
                if (!compact)
                  CallControlButton(
                    icon: cState.screenShareEnabled ? Icons.stop_screen_share_outlined : Icons.screen_share_outlined,
                    tooltip: cState.screenShareEnabled ? s.stopShareScreen : s.shareScreen,
                    highlighted: cState.screenShareEnabled,
                    onTap: () => cState.screenShareEnabled
                        ? control.stopLocalScreenShare()
                        : startScreenShareFlow(context, control.startLocalScreenShare),
                  ),
                if (showClassTools && !compact) ...[
                  const CallControlsDivider(),
                  CallControlButton(
                    icon: choral ? Icons.voice_over_off_outlined : Icons.record_voice_over_outlined,
                    tooltip: choral ? s.stopChoral : s.startChoral,
                    highlighted: choral,
                    loading: cState.isRoomActionPending,
                    onTap: () => control.updateRoomMetaData(
                      RoomMeta(type: choral ? .non : .choral).toJson(),
                      room.name ?? '',
                    ),
                  ),
                  _LayoutMenu(current: state.layoutMode),
                ],
                if (onToggleNotes != null)
                  CallControlButton(
                    icon: Icons.sticky_note_2_outlined,
                    tooltip: notesOpen ? s.hideNotes : s.showNotes,
                    highlighted: notesOpen,
                    compact: compact,
                    badge: state.visibleNotes.length,
                    onTap: onToggleNotes,
                  ),
                const CallControlsDivider(),
                CallLeaveButton(compact: compact, onConfirmed: context.read<RoomCubit>().disconnect),
              ],
            );
          },
        );
      },
    );
  }
}

class _LayoutMenu extends StatelessWidget {
  const _LayoutMenu({required this.current});

  final ParticipantsLayoutMode current;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final items = [
      (ParticipantsLayoutMode.grid, Icons.grid_view, s.adaptiveGrid),
      (ParticipantsLayoutMode.focus, Icons.person_search, s.speakerFocus),
      (ParticipantsLayoutMode.scroll, Icons.view_module_outlined, s.scrollableGrid),
    ];

    return PopupMenuButton<ParticipantsLayoutMode>(
      initialValue: current,
      tooltip: s.viewTypes,
      onSelected: context.read<RoomCubit>().changeLayoutMode,
      itemBuilder: (context) => [
        for (final (mode, icon, label) in items)
          PopupMenuItem(
            value: mode,
            child: ListTile(
              leading: ImageMultiType(url: icon),
              title: DrawableText(text: label),
              selected: mode == current,
            ),
          ),
      ],
      child: IgnorePointer(
        child: CallControlButton(icon: Icons.dashboard_outlined, tooltip: s.viewTypes, onTap: () {}),
      ),
    );
  }
}
