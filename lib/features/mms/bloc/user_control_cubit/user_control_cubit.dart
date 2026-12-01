import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/api_manager/api_service.dart';
import 'package:livekit_manager/core/api_manager/api_url.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/features/mms/data/request/message_request.dart';
import 'package:livekit_manager/features/mms/data/request/update_participant_request.dart';
import 'package:m_cubit/abstraction.dart';
import 'package:m_cubit/util.dart';

part 'user_control_state.dart';

/// Manager console actions on participants (`Index/*` on the MMS manager backend).
/// Endpoints, host and request bodies are unchanged: they are shared with the other apps.
class MMSUserControlCubit extends MCubit<MMSUserControlInitial> {
  MMSUserControlCubit() : super(MMSUserControlInitial.initial());

  @override
  MMSUserControlInitial get mState => state;

  //region Helpers

  /// Runs one backend call and keeps the UI in sync:
  /// - `statuses` / `id` behave as before (id = participant identity, or '' for room-wide actions).
  /// - `pendingIds` tracks every in-flight action so each participant can show its own loading.
  Future<void> _run(String key, Future<http.Response> Function() call) async {
    emit(state.copyWith(statuses: .loading, id: key, pendingIds: {...state.pendingIds, key}));

    final result = await call();

    emit(
      state.copyWith(
        statuses: result.statusCode.success ? .done : .error,
        pendingIds: {...state.pendingIds}..remove(key),
      ),
    );
  }

  Future<http.Response> _post(String url, Map<String, dynamic> body) {
    return APIService().callApi(
      url: url,
      type: .post,
      hostName: mmsLkManageUrl,
      additional: lkAdditional,
      body: body,
    );
  }

  Map<String, dynamic> _body([Map<String, dynamic> extra = const {}]) =>
      state.updateRequest.toJson(state.room?.name)..addAll(extra);

  //endregion

  //region Room-wide actions

  Future<void> suspendAll() => _run(MMSUserControlInitial.roomKey, () => _post(PostUrl.suspendAll, _body()));

  Future<void> resumeAll() => _run(MMSUserControlInitial.roomKey, () => _post(PostUrl.resumeAll, _body()));

  Future<void> updateRoomMetaData(Map<String, dynamic> metaData, String roomId) => _run(
    MMSUserControlInitial.roomKey,
    () => _post(PostUrl.updateRoomMeta, {"name": roomId, "metadata": jsonEncode(metaData)}),
  );

  Future<void> sendMessage(MessageRequest request) async {
    await _post(PostUrl.sendMessage, request.toJson());
  }

  //endregion

  //region Participant actions

  Future<void> suspend(String participant) =>
      _run(participant, () => _post(PostUrl.suspend, _body({'identity': participant})));

  Future<void> resume(String participant) =>
      _run(participant, () => _post(PostUrl.resume, _body({'identity': participant})));

  Future<void> allowScreenShare(String participant) =>
      _run(participant, () => _post(PostUrl.allowScreenShare, _body({'identity': participant})));

  Future<void> stopScreenShare(String participant) =>
      _run(participant, () => _post(PostUrl.stopScreenShare, _body({'identity': participant})));

  Future<void> allowCamera(String participant) =>
      _run(participant, () => _post(PostUrl.allowCamera, _body({'identity': participant})));

  Future<void> stopCamera(String participant) =>
      _run(participant, () => _post(PostUrl.stopCamera, _body({'identity': participant})));

  Future<void> allowToSpeak(String participant) =>
      _run(participant, () => _post(PostUrl.allowAudio, _body({'identity': participant})));

  Future<void> mute(String participant) =>
      _run(participant, () => _post(PostUrl.stopAudio, _body({'identity': participant})));

  Future<void> revoke(Participant participant, ParticipantPermissionType type) => _run(
    participant.identity,
    () => _post(PostUrl.updateParticipant, _body(type.revokePermissions(participant))),
  );

  Future<void> grant(Participant participant, ParticipantPermissionType type) => _run(
    participant.identity,
    () => _post(PostUrl.updateParticipant, _body(type.grantPermissions(participant))),
  );

  Future<void> kick(String participant, {bool block = false}) => _run(
    participant,
    () => _post(PostUrl.kick, _body({'identity': participant, if (block) 'isBlock': true})),
  );

  //endregion

  /// The connected room: its name goes in every request body.
  void setRoom(Room? room) {
    emit(state.copyWith(request: room));
  }
}
