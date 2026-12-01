import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/util/exts.dart';
import 'package:livekit_manager/core/util/my_style.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// Rounded bar that holds the call controls. Wraps to a second line instead of overflowing.
class CallControlsBar extends StatelessWidget {
  const CallControlsBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 8.0.h),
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

/// Thin vertical separator between groups of controls.
class CallControlsDivider extends StatelessWidget {
  const CallControlsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(width: 1.0, height: 24.0, color: Colors.white24);
  }
}

/// One circular control. The icon always shows the *current* state.
class CallControlButton extends StatelessWidget {
  const CallControlButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.off = false,
    this.highlighted = false,
    this.danger = false,
    this.loading = false,
    this.compact = false,
    this.badge = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  /// Device is off (mic / camera): shown in red.
  final bool off;

  /// Feature is active (sharing, choral mode...): shown in the brand color.
  final bool highlighted;

  /// Destructive action (leave): solid red.
  final bool danger;

  final bool loading;
  final bool compact;

  /// Number shown on a small red badge (hidden when 0).
  final int badge;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color? iconColor) = switch (true) {
      _ when danger => (AppColorManager.red, Colors.white),
      _ when off => (AppColorManager.red.withValues(alpha: 0.18), AppColorManager.red),
      _ when highlighted => (AppColorManager.secondColor, Colors.white),
      _ => (Colors.white.withValues(alpha: 0.08), null),
    };
    final size = compact ? 36.0 : 44.0;

    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: .none,
        children: [
          SizedBox.square(
            dimension: size,
            child: Material(
              color: background,
              shape: const CircleBorder(),
              clipBehavior: .antiAlias,
              child: InkWell(
                onTap: loading ? null : onTap,
                child: Center(
                  child: loading
                      ? SizedBox.square(dimension: size * 0.45, child: MyStyle.loadingWidget())
                      : ImageMultiType(url: icon, color: iconColor, width: compact ? 18.0 : 22.0),
                ),
              ),
            ),
          ),
          if (badge > 0)
            PositionedDirectional(
              top: -4.0,
              end: -4.0,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18.0),
                padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 1.0),
                decoration: BoxDecoration(color: AppColorManager.red, borderRadius: BorderRadius.circular(9.0)),
                child: DrawableText(
                  text: badge > 99 ? '99+' : '$badge',
                  color: Colors.white,
                  size: 10.0,
                  textAlign: .center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Red "leave" button. Asks for confirmation, then runs [onConfirmed].
class CallLeaveButton extends StatelessWidget {
  const CallLeaveButton({super.key, required this.onConfirmed, this.compact = false});

  final Future<void> Function() onConfirmed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return CallControlButton(
      icon: Icons.call_end,
      tooltip: S.of(context).end,
      danger: true,
      compact: compact,
      onTap: () async {
        final result = await context.showDisconnectDialog();
        if (result == true) await onConfirmed();
      },
    );
  }
}

/// UI part of starting a screen share, shared by every room:
/// blocks mobile browsers (not supported) and lets the user pick a source on desktop.
/// [start] receives the picked desktop source id (null on other platforms).
Future<void> startScreenShareFlow(
  BuildContext context,
  Future<void> Function({String? desktopSourceId}) start,
) async {
  if (lkPlatformIsWebMobile()) {
    context.showFeedback(S.of(context).screenShareNotSupported, error: true);
    return;
  }

  String? sourceId;
  if (lkPlatformIsDesktop()) {
    final source = await showDialog<DesktopCapturerSource>(
      context: context,
      builder: (context) => ScreenSelectDialog(),
    );
    if (source == null) return;
    sourceId = source.id;
  }

  await start(desktopSourceId: sourceId);
}
