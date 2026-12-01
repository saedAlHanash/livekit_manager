import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:image_multi_type/image_multi_type_pakage.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/util/my_style.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/ui/widgets/controllers.dart';
import 'package:livekit_manager/features/user/data/response/user_response.dart';
import 'package:livekit_manager/generated/l10n.dart';
import 'package:m_cubit/util.dart';

/// Video tile of one class member.
/// - Connected participant: video (or avatar), name, mic state and, for students, the teacher actions.
/// - Expected student who is not connected ([user] only): dimmed placeholder marked "absent".
class ParticipantCard extends StatefulWidget {
  const ParticipantCard({
    super.key,
    required this.participant,
    this.user,
    this.fit = .contain,
    this.justShow = false,
    this.onTap,
    this.small = false,
  });

  final Participant? participant;
  final User? user;
  final VideoViewFit fit;

  /// Read-only tile (group view): no actions, no "chosen" highlight.
  final bool justShow;
  final VoidCallback? onTap;
  final bool small;

  @override
  State<ParticipantCard> createState() => _ParticipantCardState();
}

class _ParticipantCardState extends State<ParticipantCard> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  bool _choosing = false;

  @override
  void initState() {
    super.initState();
    widget.participant?.addListener(_update);
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant ParticipantCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.participant != widget.participant) {
      oldWidget.participant?.removeListener(_update);
      widget.participant?.addListener(_update);
    }
    _syncPulse();
  }

  @override
  void dispose() {
    widget.participant?.removeListener(_update);
    _pulse.dispose();
    super.dispose();
  }

  bool get _highlighted => (widget.participant?.isChosen ?? false) && !widget.justShow;

  /// The glow animation only runs while the student is speaking (it used to run on every tile).
  void _syncPulse() {
    if (_highlighted) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else if (_pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  void _update() {
    if (!mounted) return;
    _syncPulse();
    setState(() {});
  }

  Future<void> _choose(Participant participant) async {
    setState(() => _choosing = true);
    await context.read<RoomCubit>().choseUser(participant.identity);
    if (mounted) setState(() => _choosing = false);
  }

  @override
  Widget build(BuildContext context) {
    final participant = widget.participant;
    if (participant == null) return AbsentStudentCard(user: widget.user);

    final highlighted = _highlighted;
    final primaryTrack = participant.primaryTrack;
    final secondaryTrack = participant.secondaryTrack;
    final showActions = !widget.justShow && participant.isRemoteUser;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = widget.small || constraints.maxHeight < 140.0 || constraints.maxWidth < 180.0;

        return GestureDetector(
          onTap: widget.onTap,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) => DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: highlighted
                    ? [
                        BoxShadow(
                          color: AppColorManager.ampere.withValues(alpha: 0.45 * (1 - _pulse.value)),
                          spreadRadius: 6.0 * _pulse.value,
                          blurRadius: 14.0 * _pulse.value,
                        ),
                      ]
                    : null,
              ),
              child: child,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                color: AppColorManager.appBarColor,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(
                  color: highlighted ? AppColorManager.ampere : Colors.white10,
                  width: highlighted ? 3.0 : 1.0,
                ),
              ),
              clipBehavior: .hardEdge,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: primaryTrack != null
                        ? VideoTrackRenderer(primaryTrack, fit: widget.fit, renderMode: VideoRenderMode.auto)
                        : _Avatar(image: participant.image, name: participant.displayName),
                  ),
                  if (secondaryTrack != null)
                    PositionedDirectional(
                      top: 6.0,
                      end: 6.0,
                      child: Container(
                        width: compact ? 36.0 : 56.0,
                        height: compact ? 36.0 : 56.0,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColorManager.secondColor, width: 2.0),
                          color: AppColorManager.secondColor,
                        ),
                        clipBehavior: .hardEdge,
                        child: VideoTrackRenderer(secondaryTrack, fit: VideoViewFit.cover),
                      ),
                    ),
                  if (showActions && !compact)
                    PositionedDirectional(
                      top: 6.0,
                      start: 6.0,
                      child: Row(
                        spacing: 6.0,
                        children: [
                          _QuickAction(
                            icon: highlighted ? Icons.record_voice_over : Icons.record_voice_over_outlined,
                            tooltip: highlighted ? S.of(context).chosenToSpeak : S.of(context).chooseToSpeak,
                            active: highlighted,
                            loading: _choosing,
                            onTap: () => _choose(participant),
                          ),
                          _QuickAction(
                            icon: Icons.waving_hand,
                            tooltip: S.of(context).applauseForStudent,
                            onTap: () => sendApplause(context, participant),
                          ),
                        ],
                      ),
                    ),
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: 0,
                    child: _NameBar(
                      participant: participant,
                      compact: compact,
                      trailing: showActions ? ParticipantActionsMenu(participant: participant) : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NameBar extends StatelessWidget {
  const _NameBar({required this.participant, required this.compact, this.trailing});

  final Participant participant;
  final bool compact;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final micOn = !participant.isMuted;
    final name = participant.isLocalUser ? '${participant.displayName} (${S.of(context).you})' : participant.displayName;

    return Container(
      padding: EdgeInsetsDirectional.only(start: 8.0, end: trailing == null ? 8.0 : 0.0),
      constraints: BoxConstraints(minHeight: compact ? 24.0 : 30.0),
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: .bottomCenter, end: .topCenter, colors: [Colors.black87, Colors.transparent]),
      ),
      child: Row(
        children: [
          Tooltip(
            message: micOn ? S.of(context).micOn : S.of(context).micOff,
            child: ImageMultiType(
              url: micOn ? Icons.mic : Icons.mic_off,
              color: micOn ? AppColorManager.green : AppColorManager.red,
              width: compact ? 13.0 : 16.0,
              height: compact ? 13.0 : 16.0,
            ),
          ),
          const SizedBox(width: 4.0),
          Expanded(
            child: DrawableText(text: name, color: Colors.white, size: compact ? 10.0 : 12.0, maxLines: 1),
          ),
          if (participant.isSuspend)
            Tooltip(
              message: S.of(context).suspended,
              child: ImageMultiType(url: Icons.pause_circle_outline, color: AppColorManager.ampere, width: 16.0),
            ),
          ?trailing,
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.loading = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox.square(
        dimension: 30.0,
        child: Material(
          color: active ? AppColorManager.ampere : Colors.black54,
          shape: const CircleBorder(),
          clipBehavior: .antiAlias,
          child: InkWell(
            onTap: loading ? null : onTap,
            child: Center(
              child: loading
                  ? SizedBox.square(dimension: 14.0, child: MyStyle.loadingWidget())
                  : ImageMultiType(url: icon, color: active ? Colors.black : Colors.white, width: 16.0),
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.image, required this.name});

  final String image;
  final String name;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = (constraints.biggest.shortestSide * 0.4).clamp(24.0, 120.0);
        final hasImage = image.isNotEmpty && image != 'null';

        return Center(
          child: hasImage
              ? RoundImageWidget(url: image, width: size, height: size, radios: size)
              : CircleAvatar(
                  radius: size / 2,
                  backgroundColor: AppColorManager.secondColor.withValues(alpha: 0.35),
                  child: DrawableText(
                    text: name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                    color: Colors.white,
                    size: size * 0.4,
                    fontWeight: .bold,
                  ),
                ),
        );
      },
    );
  }
}

/// Expected student (from the class list) who has not joined yet.
class AbsentStudentCard extends StatelessWidget {
  const AbsentStudentCard({super.key, this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    final name = user?.studentName ?? '-';

    return Opacity(
      opacity: 0.45,
      child: Container(
        decoration: BoxDecoration(
          color: AppColorManager.appBarColor,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.white10),
        ),
        clipBehavior: .hardEdge,
        child: Stack(
          children: [
            Positioned.fill(
              child: (user?.studentImage).isBlank
                  ? _Avatar(image: '', name: name)
                  : _Avatar(image: user!.studentImage.fixImageAvatar, name: name),
            ),
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: Container(
                color: Colors.black54,
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                child: DrawableText(
                  text: '$name · ${S.of(context).absent}',
                  color: Colors.white,
                  size: 11.0,
                  maxLines: 1,
                  matchParent: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
