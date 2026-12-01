part of 'user_control_cubit.dart';

class UserControlInitial extends AbstractState<String> {
  const UserControlInitial({
    required super.result,
    super.error,
    super.request,
    super.statuses,
    super.createUpdateRequest,
    super.id,
    this.pendingIds = const {},
  });

  /// Key used in [id] / [pendingIds] for room-wide actions (suspend all, choral mode...).
  static const roomKey = '';

  /// Identities (or [roomKey]) with a backend action still in flight.
  final Set<String> pendingIds;

  LocalParticipant? get localParticipant => request;

  UpdateParticipantRequest get updateRequest => createUpdateRequest;

  bool get micEnabled => localParticipant?.isMicrophoneEnabled() == true;

  bool get cameraEnabled => localParticipant?.isCameraEnabled() == true;

  bool get screenShareEnabled => localParticipant?.isScreenShareEnabled() == true;

  bool isPending(String identity) => pendingIds.contains(identity);

  bool get isRoomActionPending => pendingIds.contains(roomKey);

  factory UserControlInitial.initial() {
    return UserControlInitial(
      result: '',
      createUpdateRequest: UpdateParticipantRequest.fromJson({}),
    );
  }

  @override
  List<Object> get props => [
    statuses,
    result,
    error,
    ?request,
    ?createUpdateRequest,
    ?id,
    ?filterRequest,
    pendingIds,
  ];

  UserControlInitial copyWith({
    CubitStatuses? statuses,
    String? result,
    String? error,
    dynamic id,
    LocalParticipant? request,
    UpdateParticipantRequest? updateRequest,
    Set<String>? pendingIds,
  }) {
    return UserControlInitial(
      statuses: statuses ?? this.statuses,
      result: result ?? this.result,
      error: error ?? this.error,
      id: id ?? this.id,
      request: request ?? this.request,
      createUpdateRequest: updateRequest ?? createUpdateRequest,
      pendingIds: pendingIds ?? this.pendingIds,
    );
  }
}
