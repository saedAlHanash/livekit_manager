import 'dart:math' as math;

import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/ui/widgets/controls.dart';
import 'package:livekit_manager/features/room/ui/widgets/local_media.dart';
import 'package:livekit_manager/features/room/ui/widgets/notes_widget.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/floating_local_user.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/participants_layout.dart';
import 'package:livekit_manager/features/user/bloc/users_cubit/users_cubit.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// Teacher classroom. The layout follows the size of the page (it usually runs inside an iframe):
/// - wide: stage + side panel (teacher camera and notes);
/// - medium / small: stage with a floating teacher camera, notes in a drawer;
/// - picture-in-picture (very small): stage and the essential controls only.
class TeacherPage extends StatefulWidget {
  const TeacherPage({super.key});

  static const wideBreakpoint = 900.0;

  /// Below this the page is treated as a mini / picture-in-picture window.
  static bool isTiny(Size size) => size.width < 480.0 || size.height < 360.0;

  @override
  State<StatefulWidget> createState() => _TeacherPageState();
}

class _TeacherPageState extends State<TeacherPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _notesOpen = false;

  void _toggleNotes() {
    final scaffold = _scaffoldKey.currentState;
    if (scaffold == null) return;
    scaffold.isEndDrawerOpen ? scaffold.closeEndDrawer() : scaffold.openEndDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersCubit, UsersInitial>(
      listenWhen: (p, c) => c.done,
      listener: (context, state) {
        context.read<RoomCubit>().setExpectedUsers(state.result);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final tiny = TeacherPage.isTiny(size);
          final wide = !tiny && size.width >= TeacherPage.wideBreakpoint;
          final padding = tiny ? 6.0 : 12.0;

          return Scaffold(
            key: _scaffoldKey,
            onEndDrawerChanged: (open) => setState(() => _notesOpen = open),
            endDrawer: wide
                ? null
                : Drawer(
                    width: math.min(340.0, size.width * 0.85),
                    backgroundColor: AppColorManager.mainColorDark,
                    child: const SafeArea(
                      child: Padding(padding: EdgeInsets.all(8.0), child: NotesWidget()),
                    ),
                  ),
            body: Padding(
              padding: EdgeInsets.fromLTRB(padding, padding, padding, 0),
              child: Column(
                children: [
                  if (!tiny) const _RoomHeader(),
                  Expanded(
                    child: Row(
                      spacing: 12.0,
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, stage) => Stack(
                              children: [
                                const Positioned.fill(child: ParticipantsLayout()),
                                if (!wide && !tiny)
                                  BlocBuilder<RoomCubit, RoomInitial>(
                                    buildWhen: (p, c) => p.result.localParticipant != c.result.localParticipant,
                                    builder: (context, state) => FloatingLocalUser(
                                      constraints: stage,
                                      localParticipant: state.result.localParticipant,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (wide) const SizedBox(width: 300.0, child: _SidePanel()),
                      ],
                    ),
                  ),
                  ControlsWidget(
                    compact: tiny,
                    onToggleNotes: wide ? null : _toggleNotes,
                    notesOpen: _notesOpen,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Teacher camera on top, notes below.
class _SidePanel extends StatelessWidget {
  const _SidePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(color: AppColorManager.tileColor, borderRadius: BorderRadius.circular(12.0)),
      child: const Column(
        spacing: 10.0,
        children: [
          AspectRatio(aspectRatio: 16 / 9, child: LocalMedia()),
          Expanded(child: NotesWidget()),
        ],
      ),
    );
  }
}

/// "Live" marker and how many students of the class list are connected.
class _RoomHeader extends StatelessWidget {
  const _RoomHeader();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        final remotes = state.participantTracksWithoutMe.length;
        final total = state.expectedUsers.length;
        final present = state.allRoomMembers.where((m) => m.participant != null && m.user != null).length;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            spacing: 8.0,
            children: [
              Container(
                width: 8.0,
                height: 8.0,
                decoration: const BoxDecoration(color: AppColorManager.green, shape: BoxShape.circle),
              ),
              DrawableText(text: s.liveSession, fontWeight: .bold, size: 13.0),
              const Spacer(),
              DrawableText(
                text: total > 0 ? s.presentCount(present, total) : s.participantsCount(remotes),
                size: 12.0,
                color: AppColorManager.grey,
              ),
            ],
          ),
        );
      },
    );
  }
}
