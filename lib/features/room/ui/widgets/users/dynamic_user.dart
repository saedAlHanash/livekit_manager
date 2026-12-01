import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:lk_assistant/features/room/ui/widgets/users/local_user.dart';
import 'package:lk_assistant/features/room/ui/widgets/users/remote_user.dart';

/// Renders a participant's media, local or remote.
class DynamicUser extends StatelessWidget {
  const DynamicUser({super.key, required this.participant, this.fit = VideoViewFit.contain});

  final VideoViewFit fit;
  final Participant participant;

  @override
  Widget build(BuildContext context) {
    if (participant is LocalParticipant) {
      return LocalUser(participant: participant);
    } else if (participant is RemoteParticipant) {
      return RemoteUser(participant: participant, fit: fit);
    }
    throw UnimplementedError('Unknown participant type');
  }
}
