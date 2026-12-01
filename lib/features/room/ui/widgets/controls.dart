import 'package:flutter/material.dart';
import 'package:flutter_background/flutter_background.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:lk_assistant/core/api_manager/api_service.dart';
import 'package:lk_assistant/core/extensions/extensions.dart';
import 'package:lk_assistant/core/strings/app_color_manager.dart';
import 'package:lk_assistant/core/strings/enum_manager.dart';
import 'package:lk_assistant/core/util/exts.dart';
import 'package:lk_assistant/core/util/my_style.dart';
import 'package:lk_assistant/core/widgets/menu_widget.dart';
import 'package:lk_assistant/core/widgets/my_button.dart';
import 'package:lk_assistant/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:lk_assistant/generated/l10n.dart';
import 'package:permission_handler/permission_handler.dart';

/// Bottom controls bar. Picks the presenter (sharer) or viewer set of controls
/// from the local participant's type, exactly like before.
class RoomControls extends StatelessWidget {
  const RoomControls({
    super.key,
    required this.room,
    required this.participant,
    required this.focusMode,
    required this.onToggleFocus,
    this.compact = false,
  });

  final Room room;
  final LocalParticipant participant;
  final bool focusMode;
  final VoidCallback onToggleFocus;

  /// Smaller buttons for tiny viewports (e.g. picture-in-picture).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return participant.userType == LkUserType.sharer
        ? PresenterControls(participant: participant, compact: compact)
        : ViewerControls(
            participant: participant,
            compact: compact,
            focusMode: focusMode,
            onToggleFocus: onToggleFocus,
          );
  }
}

//region Presenter (sharer)

/// Controls for the presenter: microphone, screen share, leave.
class PresenterControls extends StatefulWidget {
  const PresenterControls({super.key, required this.participant, this.compact = false});

  final LocalParticipant participant;
  final bool compact;

  @override
  State<PresenterControls> createState() => _PresenterControlsState();
}

class _PresenterControlsState extends State<PresenterControls> {
  LocalParticipant get participant => widget.participant;

  @override
  void initState() {
    super.initState();
    participant.addListener(_onChange);
  }

  @override
  void didUpdateWidget(covariant PresenterControls oldWidget) {
    if (oldWidget.participant != participant) {
      oldWidget.participant.removeListener(_onChange);
      participant.addListener(_onChange);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    participant.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final micOn = participant.isMicrophoneEnabled();
    final sharing = participant.isScreenShareEnabled();

    return _ControlsBar(
      children: [
        _ControlButton(
          icon: micOn ? Icons.mic : Icons.mic_off,
          tooltip: micOn ? s.turnOffMic : s.turnOnMic,
          off: !micOn,
          compact: widget.compact,
          onTap: () => participant.setMicrophoneEnabled(!micOn),
        ),
        _ControlButton(
          icon: sharing ? Icons.stop_screen_share_outlined : Icons.screen_share_outlined,
          tooltip: sharing ? s.stopShareScreen : s.shareScreen,
          highlighted: sharing,
          compact: widget.compact,
          onTap: () => sharing
              ? _disableScreenShare(participant)
              : _enableScreenShare(
                  context,
                  participant,
                  androidNotificationText: 'LiveKit Example is sharing the screen.',
                  logDesktopSource: true,
                ),
        ),
        _LeaveButton(compact: widget.compact),
      ],
    );
  }
}

//endregion

//region Viewer (user)

/// Controls for a viewer: quick notes, request to speak or media toggles, focus view, leave.
class ViewerControls extends StatefulWidget {
  const ViewerControls({
    super.key,
    required this.participant,
    required this.focusMode,
    required this.onToggleFocus,
    this.compact = false,
  });

  final LocalParticipant participant;
  final bool focusMode;
  final VoidCallback onToggleFocus;
  final bool compact;

  @override
  State<ViewerControls> createState() => _ViewerControlsState();
}

class _ViewerControlsState extends State<ViewerControls> {
  LocalParticipant get participant => widget.participant;

  @override
  void initState() {
    super.initState();
    participant.addListener(_onChange);
  }

  @override
  void didUpdateWidget(covariant ViewerControls oldWidget) {
    if (oldWidget.participant != participant) {
      oldWidget.participant.removeListener(_onChange);
      participant.addListener(_onChange);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    participant.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  Future<void> _enableVideo() async {
    if (await Permission.camera.isGranted) {
      await participant.setCameraEnabled(true);
    } else {
      await Permission.camera.request();
    }
  }

  Future<void> _sendNote(NotesMessages note) async {
    await context.read<RoomCubit>().sendMessage(note.name);
    if (mounted) context.showFeedback(S.of(context).noteSent);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        final micOn = participant.isMicrophoneEnabled();
        final cameraOn = participant.isCameraEnabled();
        final sharing = participant.isScreenShareEnabled();

        return _ControlsBar(
          children: [
            _NotesMenu(compact: widget.compact, onSelected: _sendNote),
            if (!participant.permissions.canPublish)
              _RequestToSpeakButton(
                waiting: state.loadingPermissions,
                compact: widget.compact,
                onTap: () => context.read<RoomCubit>().raiseHand(),
              )
            else ...[
              _ControlButton(
                icon: micOn ? Icons.mic : Icons.mic_off,
                tooltip: micOn ? s.turnOffMic : s.turnOnMic,
                off: !micOn,
                compact: widget.compact,
                onTap: () => participant.setMicrophoneEnabled(!micOn),
              ),
              _ControlButton(
                icon: cameraOn ? Icons.videocam : Icons.videocam_off,
                tooltip: cameraOn ? s.turnOffCamera : s.turnOnCamera,
                off: !cameraOn,
                compact: widget.compact,
                onTap: () => cameraOn ? participant.setCameraEnabled(false) : _enableVideo(),
              ),
              _ControlButton(
                icon: sharing ? Icons.stop_screen_share_outlined : Icons.screen_share_outlined,
                tooltip: sharing ? s.stopShareScreen : s.shareScreen,
                highlighted: sharing,
                compact: widget.compact,
                onTap: () => sharing
                    ? _disableScreenShare(participant)
                    : _enableScreenShare(context, participant, androidNotificationText: 'MMS is sharing the screen.'),
              ),
            ],
            _ControlButton(
              icon: widget.focusMode ? Icons.view_carousel_outlined : Icons.fullscreen,
              tooltip: widget.focusMode ? s.exitFullScreen : s.fullScreen,
              highlighted: widget.focusMode,
              compact: widget.compact,
              onTap: widget.onToggleFocus,
            ),
            _LeaveButton(compact: widget.compact),
          ],
        );
      },
    );
  }
}

class _NotesMenu extends StatelessWidget {
  const _NotesMenu({required this.onSelected, required this.compact});

  final ValueChanged<NotesMessages> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: S.of(context).sendNote,
      child: _ButtonShape(
        compact: compact,
        child: DynamicPopupMenu(
          icon: Icons.sticky_note_2_outlined,
          items: NotesMessages.values
              .map((e) => PopupMenuItemModel(icon: e.icon, label: e.label, onTap: () => onSelected(e)))
              .toList(),
        ),
      ),
    );
  }
}

class _RequestToSpeakButton extends StatelessWidget {
  const _RequestToSpeakButton({required this.waiting, required this.onTap, required this.compact});

  final bool waiting;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return MyButton(
      width: compact ? 150.0 : 200.0,
      color: AppColorManager.mainColor,
      onTap: onTap,
      startIcon: waiting ? MyStyle.loadingWidget(size: 25.0, color: Colors.white) : null,
      endIcon: waiting ? null : const ImageMultiType(url: Icons.back_hand_outlined, color: Colors.white),
      text: waiting ? s.waitingForApproval : s.requestToSpeak,
    );
  }
}

//endregion

//region Shared pieces

class _ControlsBar extends StatelessWidget {
  const _ControlsBar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 10.0.h),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
            decoration: BoxDecoration(color: AppColorManager.appBarColor, borderRadius: BorderRadius.circular(32.0)),
            child: Wrap(
              alignment: .center,
              crossAxisAlignment: .center,
              spacing: 8.0,
              runSpacing: 8.0,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular surface shared by every control so the bar looks consistent.
class _ButtonShape extends StatelessWidget {
  const _ButtonShape({required this.child, required this.compact, this.color});

  final Widget child;
  final bool compact;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 36.0 : 44.0;
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: color ?? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
        shape: const CircleBorder(),
        clipBehavior: .antiAlias,
        child: Center(child: child),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.off = false,
    this.highlighted = false,
    this.compact = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  /// Device is off (mic / camera): shown in red.
  final bool off;

  /// Feature is active (sharing, focus view): shown in the brand color.
  final bool highlighted;

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (Color? background, Color? iconColor) = switch (true) {
      _ when off => (AppColorManager.red.withValues(alpha: 0.15), AppColorManager.red),
      _ when highlighted => (AppColorManager.mainColor, Colors.white),
      _ => (null, null),
    };

    return Tooltip(
      message: tooltip,
      child: _ButtonShape(
        compact: compact,
        color: background,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: ImageMultiType(url: icon, color: iconColor, width: compact ? 18.0 : 22.0),
          ),
        ),
      ),
    );
  }
}

class _LeaveButton extends StatelessWidget {
  const _LeaveButton({required this.compact});

  final bool compact;

  Future<void> _onTap(BuildContext context) async {
    final cubit = context.read<RoomCubit>();
    final result = await context.showDisconnectDialog();
    if (result == true) await cubit.disconnect();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: S.of(context).leave,
      child: _ButtonShape(
        compact: compact,
        color: AppColorManager.red,
        child: InkWell(
          onTap: () => _onTap(context),
          child: Center(
            child: ImageMultiType(url: Icons.call_end, color: Colors.white, width: compact ? 18.0 : 22.0),
          ),
        ),
      ),
    );
  }
}

//endregion

//region Screen share (same flow as before for every platform)

Future<void> _enableScreenShare(
  BuildContext context,
  LocalParticipant participant, {
  required String androidNotificationText,
  bool logDesktopSource = false,
}) async {
  if (lkPlatformIsDesktop()) {
    try {
      final source = await showDialog<DesktopCapturerSource>(
        context: context,
        builder: (context) => ScreenSelectDialog(),
      );

      if (source == null) return;

      if (logDesktopSource) loggerObject.d('DesktopCapturerSource: ${source.id}');
      final track = await LocalVideoTrack.createScreenShareTrack(
        ScreenShareCaptureOptions(sourceId: source.id, maxFrameRate: 15.0),
      );
      await participant.publishVideoTrack(track);
    } catch (e) {
      loggerObject.e('could not publish video: $e');
    }
    return;
  }

  if (lkPlatformIs(PlatformType.android)) {
    final hasCapturePermission = await Helper.requestCapturePermission();
    if (!hasCapturePermission) return;

    Future<void> requestBackgroundPermission([bool isRetry = false]) async {
      // Required for android screenshare.
      try {
        var hasPermissions = await FlutterBackground.hasPermissions;
        if (!isRetry) {
          final androidConfig = FlutterBackgroundAndroidConfig(
            notificationTitle: 'Screen Sharing',
            notificationText: androidNotificationText,
            notificationImportance: AndroidNotificationImportance.normal,
            notificationIcon: const AndroidResource(name: 'livekit_ic_launcher', defType: 'mipmap'),
          );
          hasPermissions = await FlutterBackground.initialize(androidConfig: androidConfig);
        }
        if (hasPermissions && !FlutterBackground.isBackgroundExecutionEnabled) {
          await FlutterBackground.enableBackgroundExecution();
        }
      } catch (e) {
        if (!isRetry) {
          return await Future<void>.delayed(const Duration(seconds: 1), () => requestBackgroundPermission(true));
        }
        loggerObject.e('could not publish video: $e');
      }
    }

    await requestBackgroundPermission();
  }

  if (lkPlatformIsWebMobile()) {
    if (context.mounted) context.showFeedback(S.of(context).screenShareNotSupported, error: true);
    return;
  }
  await participant.setScreenShareEnabled(true, captureScreenAudio: true);
}

Future<void> _disableScreenShare(LocalParticipant participant) async {
  await participant.setScreenShareEnabled(false);

  if (lkPlatformIs(PlatformType.android)) {
    try {
      await FlutterBackground.disableBackgroundExecution();
    } catch (error) {
      loggerObject.e('error disabling screen share: $error');
    }
  }
}

//endregion
