part of 'user_control_cubit.dart';

class MMSUserControlInitial extends AbstractState<String> {
  const MMSUserControlInitial({
    required super.result,
    super.error,
    super.request,
    super.statuses,
    super.createUpdateRequest,
    super.id,
    this.pendingIds = const {},
  });

  /// Key used in [id] / [pendingIds] for room-wide actions (suspend all / resume all).
  static const roomKey = '';

  /// Identities (or [roomKey]) with a backend action still in flight.
  final Set<String> pendingIds;

  Room? get room => request as Room?;

  LocalParticipant? get localParticipant => room?.localParticipant;

  UpdateParticipantRequest get updateRequest => createUpdateRequest;

  bool isPending(String identity) => pendingIds.contains(identity);

  bool get isRoomActionPending => pendingIds.contains(roomKey);

  factory MMSUserControlInitial.initial() {
    return MMSUserControlInitial(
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

  MMSUserControlInitial copyWith({
    CubitStatuses? statuses,
    String? result,
    String? error,
    dynamic id,
    Room? request,
    UpdateParticipantRequest? updateRequest,
    Set<String>? pendingIds,
  }) {
    return MMSUserControlInitial(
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
