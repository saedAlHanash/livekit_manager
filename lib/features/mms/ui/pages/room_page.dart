import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/core/widgets/app_bar/app_bar_widget.dart';
import 'package:livekit_manager/features/mms/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/mms/bloc/user_control_cubit/user_control_cubit.dart';
import 'package:livekit_manager/features/mms/ui/widgets/controls.dart';
import 'package:livekit_manager/features/mms/ui/widgets/notes_widget.dart';
import 'package:livekit_manager/features/mms/ui/widgets/participants_panel.dart';
import 'package:livekit_manager/features/mms/ui/widgets/room_stage.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// Width-based layout of the manager console (measured on the page itself, so it also works inside an iframe).
enum RoomLayout {
  /// < 840: stage only; participants in the start drawer, requests in the end drawer.
  compact,

  /// 840–1199: participants + stage; requests in the end drawer.
  medium,

  /// ≥ 1200: participants + stage + requests.
  expanded;

  static RoomLayout of(double width) {
    if (width >= 1200) return expanded;
    if (width >= 840) return medium;
    return compact;
  }
}

class MMSManagerPage extends StatelessWidget {
  const MMSManagerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = RoomLayout.of(constraints.maxWidth);
        final gap = 12.0.w;

        return BlocListener<MMSUserControlCubit, MMSUserControlInitial>(
          // One backend action finished: tell the manager whether it worked (the API layer is silent).
          listenWhen: (p, c) => c.pendingIds.length < p.pendingIds.length,
          listener: (context, state) => _showActionResult(context, success: state.statuses != .error),
          child: Scaffold(
            appBar: AppBarWidget(
              title: const _RoomTitle(),
              actions: [
                if (layout != .expanded) const _RequestsButton(),
                8.0.horizontalSpace,
              ],
            ),
            drawer: layout == .compact ? const Drawer(child: SafeArea(child: ParticipantsPanel())) : null,
            endDrawer: layout != .expanded
                ? Drawer(
                    width: 380.0,
                    backgroundColor: AppColorManager.appBarColor,
                    child: const SafeArea(child: NotesWidget()),
                  )
                : null,
            body: Padding(
              padding: EdgeInsets.all(gap),
              child: Row(
                crossAxisAlignment: .stretch,
                spacing: gap,
                children: [
                  if (layout != .compact) SizedBox(width: 320.0.w, child: const ParticipantsPanel()),
                  const Expanded(child: RoomStage()),
                  if (layout == .expanded) SizedBox(width: 340.0.w, child: const NotesWidget()),
                ],
              ),
            ),
            bottomNavigationBar: Material(
              color: AppColorManager.appBarColor,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: gap, vertical: 10.0.h),
                  child: const Center(
                    heightFactor: 1.0,
                    child: SingleChildScrollView(
                      scrollDirection: .horizontal,
                      child: ControlsWidget(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static void _showActionResult(BuildContext context, {required bool success}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: .floating,
          width: 360.0,
          duration: const Duration(seconds: 2),
          backgroundColor: success ? AppColorManager.green : AppColorManager.red,
          content: DrawableText(
            text: success ? S.of(context).actionDone : S.of(context).actionFailed,
            color: Colors.white,
            drawablePadding: 8.0.w,
            drawableStart: ImageMultiType(
              url: success ? Icons.check_circle_outline : Icons.error_outline,
              color: Colors.white,
              width: 20.0.r,
              height: 20.0.r,
            ),
          ),
        ),
      );
  }
}

class _RoomTitle extends StatelessWidget {
  const _RoomTitle();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MMSRoomCubit, MMSRoomInitial>(
      builder: (context, state) {
        final name = state.result.name ?? '';
        return DrawableText(
          text: name.isEmpty ? S.of(context).liveSession : name,
          size: 18.0.spMin,
          fontFamily: FontManager.bold.name,
          maxLines: 1,
          drawablePadding: 10.0.w,
          drawableStart: Container(
            width: 10.0.r,
            height: 10.0.r,
            decoration: const BoxDecoration(color: AppColorManager.green, shape: .circle),
          ),
          drawableEnd: Container(
            padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0).r,
            decoration: BoxDecoration(
              color: AppColorManager.secondColor.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(10.0).r,
            ),
            child: DrawableText(
              text: S.of(context).participantsCount(state.participant.length),
              size: 12.0.sp,
            ),
          ),
        );
      },
    );
  }
}

/// Opens the requests drawer; shows how many requests/messages are waiting.
class _RequestsButton extends StatelessWidget {
  const _RequestsButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MMSRoomCubit, MMSRoomInitial>(
      builder: (context, state) {
        // changeScreen notes are not rendered in the list, so they don't count.
        // Only permission requests and messages are rendered in the list, so only they count.
        final count = state.requestPermissions
            .where((e) => e.action == MMSManagerActions.requestPermission || e.action == MMSManagerActions.message)
            .length;
        return IconButton(
          tooltip: S.of(context).notes,
          onPressed: () => Scaffold.of(context).openEndDrawer(),
          icon: Badge(
            isLabelVisible: count > 0,
            backgroundColor: AppColorManager.red,
            label: DrawableText(text: '$count', size: 10.0.sp, color: Colors.white),
            child: ImageMultiType(url: Icons.pan_tool_outlined, width: 24.0.r, height: 24.0.r),
          ),
        );
      },
    );
  }
}
