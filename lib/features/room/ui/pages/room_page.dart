import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lk_assistant/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:lk_assistant/features/room/ui/widgets/controls.dart';
import 'package:lk_assistant/features/room/ui/widgets/participants_strip.dart';
import 'package:lk_assistant/features/room/ui/widgets/room_stage.dart';

/// In-session screen: stage + other participants + controls.
///
/// Adapts to the available space (it may run inside an iframe or a picture-in-picture window):
/// - wide (>= 900 px): participants in a side column;
/// - normal: participants in a strip under the stage;
/// - tiny (height < 420 or width < 360): stage only, compact controls.
class RoomPage extends StatefulWidget {
  const RoomPage({super.key});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  /// UI only: hides the other participants to give the stage all the space.
  bool _focusMode = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        final local = state.result.localParticipant;

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tiny = constraints.maxHeight < 420 || constraints.maxWidth < 360;
                final wide = constraints.maxWidth >= 900;
                final gap = tiny ? 6.0 : 12.0;
                final showOthers = !_focusMode && !tiny && state.participantTracksWithoutSelected.isNotEmpty;

                final Widget content = switch (true) {
                  _ when !showOthers => const RoomStage(),
                  _ when wide => Row(
                    crossAxisAlignment: .stretch,
                    spacing: gap,
                    children: const [
                      Expanded(child: RoomStage()),
                      SizedBox(width: 220.0, child: ParticipantsStrip(axis: Axis.vertical)),
                    ],
                  ),
                  _ => Column(
                    crossAxisAlignment: .stretch,
                    spacing: gap,
                    children: const [
                      Expanded(child: RoomStage()),
                      SizedBox(height: ParticipantsStrip.tileHeight, child: ParticipantsStrip()),
                    ],
                  ),
                };

                return Column(
                  children: [
                    Expanded(
                      child: Padding(padding: EdgeInsetsDirectional.fromSTEB(gap, gap, gap, 0), child: content),
                    ),
                    if (local != null)
                      RoomControls(
                        room: state.result,
                        participant: local,
                        compact: tiny,
                        focusMode: _focusMode,
                        onToggleFocus: () => setState(() => _focusMode = !_focusMode),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
