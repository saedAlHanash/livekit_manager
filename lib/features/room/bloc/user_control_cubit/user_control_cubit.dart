import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/api_manager/api_service.dart';
import 'package:livekit_manager/core/api_manager/api_url.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/features/room/data/request/change_track_request.dart';
import 'package:livekit_manager/features/room/data/request/message_request.dart';
import 'package:livekit_manager/features/room/data/request/update_participant_request.dart';
import 'package:m_cubit/abstraction.dart';

part 'user_control_state.dart';

/// Manager actions on participants. Every action is a POST to the LiveKit manager backend;
/// endpoints and request bodies must stay unchanged (shared with the other apps).
class UserControlCubit extends MCubit<UserControlInitial> {
  UserControlCubit() : super(UserControlInitial.initial());

  //region Helpers

  /// Runs one backend call and keeps the UI state in sync:
  /// - `statuses` / `id` behave exactly as before (id = participant identity, or '' for room-wide actions).
  /// - `pendingIds` tracks every in-flight action so several participants can show their own loading.
  Future<void> _run(String key, Future<http.Response> Function() call) async {
    emit(
      state.copyWith(
        statuses: .loading,
        id: key,
        pendingIds: {...state.pendingIds, key},
      ),
    );

    final result = await call();

    emit(
      state.copyWith(
        statuses: result.statusCode.success ? .done : .error,
        pendingIds: {...state.pendingIds}..remove(key),
      ),
    );
  }

  Future<http.Response> _post(String url, [Map<String, dynamic> extra = const {}]) {
    return APIService().callApi(
      url: url,
      type: .post,
      body: state.updateRequest.toJson()..addAll(extra),
    );
  }

  //endregion

  //region Room-wide actions

  Future<void> suspendAll() => _run(UserControlInitial.roomKey, () => _post(PostUrl.suspendAll));

  Future<void> resumeAll() => _run(UserControlInitial.roomKey, () => _post(PostUrl.resumeAll));

  Future<void> sendMessage(MessageRequest request) async {
    await APIService().callApi(
      url: PostUrl.sendMessage,
      type: .post,
      body: request.toJson(),
    );
  }

  //endregion

  //region Participant actions

  Future<void> suspend(String participant) =>
      _run(participant, () => _post(PostUrl.suspend, {'identity': participant}));

  Future<void> resume(String participant) => _run(participant, () => _post(PostUrl.resume, {'identity': participant}));

  Future<void> allowScreenShare(String participant) =>
      _run(participant, () => _post(PostUrl.allowScreenShare, {'identity': participant}));

  Future<void> stopScreenShare(String participant) =>
      _run(participant, () => _post(PostUrl.stopScreenShare, {'identity': participant}));

  Future<void> allowCamera(String participant) =>
      _run(participant, () => _post(PostUrl.allowCamera, {'identity': participant}));

  Future<void> stopCamera(String participant) =>
      _run(participant, () => _post(PostUrl.stopCamera, {'identity': participant}));

  Future<void> allowToSpeak(String participant) =>
      _run(participant, () => _post(PostUrl.allowAudio, {'identity': participant}));

  Future<void> mute(String participant) => _run(participant, () => _post(PostUrl.stopAudio, {'identity': participant}));

  Future<void> revoke(Participant participant, PermissionType type) =>
      _run(participant.identity, () => _post(PostUrl.updateParticipant, type.revokePermissions(participant)));

  Future<void> grant(Participant participant, PermissionType type) =>
      _run(participant.identity, () => _post(PostUrl.updateParticipant, type.grantPermissions(participant)));

  Future<void> kick(String participant, {bool block = false}) => _run(
    participant,
    () => _post(PostUrl.kick, {
      'identity': participant,
      if (block) 'isBlock': true,
    }),
  );

  //endregion
}
