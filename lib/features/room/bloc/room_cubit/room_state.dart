part of 'room_cubit.dart';

class RoomInitial extends AbstractState<Room> {
  const RoomInitial({
    required super.result,
    super.error,
    required super.request,
    super.statuses,
    super.id,
    required this.url,
    required this.token,
    required this.listener,
    required this.participants,
    required this.raiseHands,
    required this.selectedParticipantId,
    required this.haveNewNote,
    this.layoutMode = ParticipantsLayoutMode.grid,
    this.showChat = false,
    required this.expectedUsers,
    this.whiteboardAllowedUsers = const {},
    this.disconnectReason,
  });

  final String url;

  final String token;

  final bool haveNewNote;

  int get notifyIndex => id ?? 0;

  /// Cached notes the teacher acts on (raised hands and messages); other cached actions are not listed.
  List<LkMessage> get visibleNotes =>
      raiseHands.where((e) => e.action == ManagerActions.raiseHand || e.action == ManagerActions.message).toList();

  final EventsListener<RoomEvent> listener;

  final List<LkMessage> raiseHands;
  final List<Participant> participants;
  final String selectedParticipantId;
  final ParticipantsLayoutMode layoutMode;
  final bool showChat;
  final List<User> expectedUsers;
  final Set<String> whiteboardAllowedUsers;

  /// Why the room was left (set by [RoomDisconnectedEvent]); shown on the "session ended" screen.
  final DisconnectReason? disconnectReason;

  factory RoomInitial.initial() {
    final room = Room(roomOptions: RoomConfig.instance.roomOptions);
    return RoomInitial(
      id: 0,
      result: room,
      request: '',
      url: '',
      token: '',
      listener: room.createListener(),
      raiseHands: [],
      participants: const [],
      selectedParticipantId: '',
      haveNewNote: false,
      expectedUsers: const [],
      whiteboardAllowedUsers: const {},
    );
  }

  @override
  List<Object> get props => [
    statuses,
    result,
    error,
    ?request,
    ?id,
    ?filterRequest,
    listener,
    url,
    token,
    participants,
    raiseHands,
    selectedParticipantId,
    haveNewNote,
    layoutMode,
    showChat,
    expectedUsers,
    whiteboardAllowedUsers,
    ?disconnectReason,
  ];

  RoomInitial copyWith({
    CubitStatuses? statuses,
    Room? result,
    String? error,
    int? id,
    String? request,
    String? url,
    String? token,
    EventsListener<RoomEvent>? listener,
    List<Participant>? participants,
    List<LkMessage>? raiseHands,
    String? selectedParticipantId,
    bool? haveNewNote,
    ParticipantsLayoutMode? layoutMode,
    bool? showChat,
    List<User>? expectedUsers,
    Set<String>? whiteboardAllowedUsers,
    DisconnectReason? disconnectReason,
  }) {
    return RoomInitial(
      statuses: statuses ?? this.statuses,
      result: result ?? this.result,
      error: error ?? this.error,
      id: id ?? this.id,
      request: request ?? this.request,
      url: url ?? this.url,
      token: token ?? this.token,
      listener: listener ?? this.listener,
      participants: participants ?? this.participants,
      raiseHands: raiseHands ?? this.raiseHands,
      selectedParticipantId: selectedParticipantId ?? this.selectedParticipantId,
      haveNewNote: haveNewNote ?? this.haveNewNote,
      layoutMode: layoutMode ?? this.layoutMode,
      showChat: showChat ?? this.showChat,
      expectedUsers: expectedUsers ?? this.expectedUsers,
      whiteboardAllowedUsers: whiteboardAllowedUsers ?? this.whiteboardAllowedUsers,
      disconnectReason: disconnectReason ?? this.disconnectReason,
    );
  }
}
