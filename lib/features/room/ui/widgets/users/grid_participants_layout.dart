import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/participant_card.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/stage_empty_state.dart';

/// Picks the column count that gives the biggest 16:9 tiles for [count] tiles in [size].
/// Returns the column count and the tile size.
(int, Size) bestGridFit(int count, Size size, double spacing) {
  var best = (1, Size.zero);
  for (var columns = 1; columns <= count; columns++) {
    final rows = (count / columns).ceil();
    final cellW = (size.width - (columns - 1) * spacing) / columns;
    final cellH = (size.height - (rows - 1) * spacing) / rows;
    if (cellW <= 0 || cellH <= 0) continue;
    final w = math.min(cellW, cellH * 16 / 9).floorToDouble();
    if (w > best.$2.width) best = (columns, Size(w, w * 9 / 16));
  }
  return best;
}

/// Every class member (connected students first, then absent ones) in a grid that fills the stage.
/// When there are too many members for readable tiles it scrolls instead of shrinking further.
class GridParticipantsLayoutView extends StatelessWidget {
  const GridParticipantsLayoutView({super.key, this.onTap});

  final Function(Participant)? onTap;

  static const _spacing = 8.0;
  static const _minTileWidth = 160.0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        final members = state.allRoomMembers;
        if (members.isEmpty) return const StageEmptyState();

        return LayoutBuilder(
          builder: (context, constraints) {
            final (_, tile) = bestGridFit(members.length, constraints.biggest, _spacing);

            Widget card(int i) {
              final m = members[i];
              return ParticipantCard(
                participant: m.participant,
                user: m.user,
                onTap: m.participant != null ? () => onTap?.call(m.participant!) : null,
              );
            }

            if (tile.width < _minTileWidth) {
              return GridView.builder(
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 240.0,
                  crossAxisSpacing: _spacing,
                  mainAxisSpacing: _spacing,
                  childAspectRatio: 16 / 9,
                ),
                itemCount: members.length,
                itemBuilder: (context, i) => card(i),
              );
            }

            return Center(
              child: Wrap(
                alignment: .center,
                runAlignment: .center,
                spacing: _spacing,
                runSpacing: _spacing,
                children: [
                  for (var i = 0; i < members.length; i++)
                    SizedBox(width: tile.width, height: tile.height, child: card(i)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
