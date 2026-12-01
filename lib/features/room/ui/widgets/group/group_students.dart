import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/grid_participants_layout.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/participant_card.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/stage_empty_state.dart';

/// Group activity view: every participant (read-only tiles) in a grid that fills the page.
class GroupStudents extends StatelessWidget {
  const GroupStudents({super.key});

  static const _spacing = 8.0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        final members = state.participants;
        if (members.isEmpty) return const StageEmptyState();

        return LayoutBuilder(
          builder: (context, constraints) {
            final (_, tile) = bestGridFit(members.length, constraints.biggest, _spacing);

            return Center(
              child: Wrap(
                alignment: .center,
                runAlignment: .center,
                spacing: _spacing,
                runSpacing: _spacing,
                children: [
                  for (final m in members)
                    SizedBox(
                      width: tile.width,
                      height: tile.height,
                      child: ParticipantCard(participant: m, fit: VideoViewFit.contain, justShow: true),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
