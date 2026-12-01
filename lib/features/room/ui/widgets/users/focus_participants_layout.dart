import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/data/response/room_member.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/participant_card.dart';
import 'package:livekit_manager/features/room/ui/widgets/users/stage_empty_state.dart';

/// One big tile (the selected student, or the first one) plus the others in a side column,
/// or in a strip under it when the stage is narrow.
class FocusParticipantsLayoutView extends StatelessWidget {
  const FocusParticipantsLayoutView({super.key, this.onTap});

  final Function(Participant)? onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        final allMembers = state.allRoomMembers;
        if (allMembers.isEmpty) return const StageEmptyState();

        final participants = state.participantTracksWithoutMe;
        final speaker = state.selectedParticipant ?? (participants.isNotEmpty ? participants.first : null);
        final speakerMember = speaker != null
            ? allMembers.firstWhereOrNull((m) => m.identity == speaker.identity)
            : allMembers.first;

        if (speakerMember == null) return const StageEmptyState();

        final others = allMembers.where((p) => p.identity != speakerMember.identity).toList();

        void select(RoomMember m) {
          final p = m.participant;
          if (p == null) return;
          onTap == null ? context.read<RoomCubit>().selectParticipant(p.identity) : onTap?.call(p);
        }

        final main = ParticipantCard(
          participant: speakerMember.participant,
          user: speakerMember.user,
          onTap: speakerMember.participant != null ? () => onTap?.call(speakerMember.participant!) : null,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            if (others.isEmpty) return main;

            final side = constraints.maxWidth >= 700;
            final stripExtent = side ? (constraints.maxWidth * 0.2).clamp(140.0, 220.0) : 96.0;

            final strip = ListView.separated(
              scrollDirection: side ? Axis.vertical : Axis.horizontal,
              itemCount: others.length,
              separatorBuilder: (_, _) => const SizedBox.square(dimension: 8.0),
              itemBuilder: (context, i) {
                final m = others[i];
                return SizedBox(
                  width: side ? null : 96.0 * 16 / 9,
                  height: side ? stripExtent * 9 / 16 : null,
                  child: ParticipantCard(
                    participant: m.participant,
                    user: m.user,
                    onTap: () => select(m),
                    fit: .cover,
                    small: true,
                  ),
                );
              },
            );

            return Flex(
              direction: side ? Axis.horizontal : Axis.vertical,
              spacing: 8.0,
              children: [
                Expanded(child: main),
                SizedBox(width: side ? stripExtent : null, height: side ? null : stripExtent, child: strip),
              ],
            );
          },
        );
      },
    );
  }
}
