import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:lk_assistant/core/api_manager/api_service.dart';
import 'package:lk_assistant/core/api_manager/api_url.dart';
import 'package:lk_assistant/core/error/error_manager.dart';
import 'package:lk_assistant/core/extensions/extensions.dart';
import 'package:lk_assistant/core/strings/enum_manager.dart';
import 'package:lk_assistant/core/util/shared_preferences.dart';
import 'package:lk_assistant/features/room/data/request/setting_message.dart';
import 'package:m_cubit/abstraction.dart';
import 'package:permission_handler/permission_handler.dart';

part 'room_state.dart';

/// Owns the LiveKit [Room] for the presenter / viewer app.
/// Data-channel payloads must stay byte-compatible with the manager and student apps.
class RoomCubit extends MCubit<RoomInitial> {
  RoomCubit() : super(RoomInitial.initial());

  //region Setup & room events

  Future<void> initial() async {
    await Permission.microphone.request();
    await state.result.prepareConnection(state.url, state.token);
    state.result.addListener(_sortParticipants);
    setListeners();
  }

  void setListeners() {
    state.listener
      // Session ended: bump notifyIndex so the UI rebuilds.
      ..on<RoomDisconnectedEvent>((e) {
        emit(state.copyWith(id: state.notifyIndex + 1));
      })
      // Any participant change (connect, publish, unpublish...).
      ..on<ParticipantEvent>((e) {
        loggerObject.d(e.toString());
        _sortParticipants();
      })
      ..on<LocalTrackPublishedEvent>((e) => _sortParticipants())
      ..on<LocalTrackUnpublishedEvent>((e) => _sortParticipants())
      ..on<TrackSubscribedEvent>((e) => _sortParticipants())
      ..on<TrackUnsubscribedEvent>((e) => _sortParticipants())
      ..on<DataReceivedEvent>(_onDataReceived);
  }

  /// Rebuilds the list of participants that have something to show (active video),
  /// plus the local participant when it is the sharer.
  void _sortParticipants() {
    final list = <Participant>[
      ...state.result.remoteParticipants.values.where((p) => p.videoActive),
      if (state.result.localParticipant?.userType == LkUserType.sharer && state.result.localParticipant != null)
        state.result.localParticipant!,
    ];

    // Keep the current selection; otherwise default to the first participant.
    final selectedId = state.selectedParticipantId.isNotEmpty ? null : list.firstOrNull?.identity;

    emit(state.copyWith(participant: list, selectedParticipantId: selectedId, id: state.notifyIndex + 1));
  }

  //endregion

  //region Connection

  Future<void> connect() async {
    try {
      emit(state.copyWith(statuses: .loading));
      await state.result.connect(state.url, state.token, fastConnectOptions: FastConnectOptions());
      emit(state.copyWith(statuses: .done));
    } catch (e) {
      emit(state.copyWith(statuses: .error, error: e.toString()));
      showErrorFromApi(state);
    }
  }

  /// Leaves the room. The confirmation dialog is shown by the UI before calling this.
  Future<void> disconnect() async {
    try {
      await state.result.disconnect();
    } catch (e) {
      loggerObject.e(e);
    }
  }

  void setUrl(String url) => emit(state.copyWith(url: url));

  void setToken(String token) {
    AppSharedPreference.cashToken(token);
    emit(state.copyWith(token: token));
  }

  //endregion

  //region Data messages

  Future<void> _onDataReceived(DataReceivedEvent e) async {
    try {
      final message = SettingMessage.fromJson(jsonDecode(utf8.decode(e.data)));
      loggerObject.w(message.toJson());

      if (!message.toUserType.isSharer) return;

      switch (message.action) {
        case .requestPermission:
        case .requestToDisconnect:
        case .changeScreen:
          selectParticipant(message.id);
          break;

        case .message:
          emit(state.copyWith(loadingPermissions: false));
          break;
      }
    } catch (err) {
      loggerObject.i('Failed to decode: $err');
    }
  }

  Future<void> _publish(SettingMessage message) async {
    await state.result.localParticipant?.publishData(message.toBytes);
  }

  /// Asks the managers for permission to speak (waits for their reply message).
  Future<void> raiseHand() async {
    await _publish(
      SettingMessage(
        id: state.result.localParticipant?.identity ?? '',
        toUserType: LkUserType.manager,
        action: ManagerActions.requestPermission,
        metadata: {'name': state.result.localParticipant?.name, 'id': state.result.localParticipant?.identity},
      ),
    );
    emit(state.copyWith(loadingPermissions: true));
  }

  /// Sends a quick note to the managers. [message] is the [NotesMessages] name.
  Future<void> sendMessage(String message) async {
    await _publish(
      SettingMessage(
        toUserType: LkUserType.manager,
        action: ManagerActions.message,
        metadata: {
          'message': message,
          'name': state.result.localParticipant?.name,
          'id': state.result.localParticipant?.identity,
        },
      ),
    );
  }

  //endregion

  //region UI Methods

  void selectParticipant(String participantId) {
    emit(state.copyWith(selectedParticipantId: participantId));
  }

  //endregion

  @override
  Future<void> close() {
    (() async {
      state.result.removeListener(_sortParticipants);
      await state.listener.dispose();
      await state.result.dispose();
    })();
    return super.close();
  }
}
