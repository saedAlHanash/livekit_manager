import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';
import 'package:lk_assistant/core/api_manager/api_service.dart';
import 'package:lk_assistant/core/api_manager/api_url.dart';
import 'package:lk_assistant/core/extensions/extensions.dart';
import 'package:lk_assistant/core/strings/enum_manager.dart';
import 'package:lk_assistant/features/room/data/request/change_track_request.dart';
import 'package:lk_assistant/features/room/data/request/update_participant_request.dart';
import 'package:m_cubit/abstraction.dart';

part 'user_control_state.dart';

/// Participant permission actions. Every action is a POST to the LiveKit manager backend;
/// endpoints and request bodies must stay unchanged (shared with the other apps).
class UserControlCubit extends MCubit<UserControlInitial> {
  UserControlCubit() : super(UserControlInitial.initial());

  //region Helpers

  /// Runs one backend call and keeps the UI state in sync:
  /// - `statuses` behaves exactly as before.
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

  Future<http.Response> _post(String url, [Map<String, dynamic> extra = const {}]) {
    return APIService().callApi(url: url, type: .post, body: state.updateRequest.toJson()..addAll(extra));
  }

  //endregion

  //region Room-wide actions

  Future<void> suspendAll() => _run(UserControlInitial.roomKey, () => _post(PostUrl.suspendAll));

  Future<void> resumeAll() => _run(UserControlInitial.roomKey, () => _post(PostUrl.resumeAll));

  //endregion

  //region Participant actions

  Future<void> suspend(String userId) => _run(userId, () => _post(PostUrl.suspend, {'identity': userId}));

  Future<void> resume(String userId) => _run(userId, () => _post(PostUrl.resume, {'identity': userId}));

  Future<void> allowScreenShare(String userId) =>
      _run(userId, () => _post(PostUrl.allowScreenShare, {'identity': userId}));

  Future<void> stopScreenShare(String userId) =>
      _run(userId, () => _post(PostUrl.stopScreenShare, {'identity': userId}));

  Future<void> allowCamera(String userId) => _run(userId, () => _post(PostUrl.allowCamera, {'identity': userId}));

  Future<void> stopCamera(String userId) => _run(userId, () => _post(PostUrl.stopCamera, {'identity': userId}));

  Future<void> allowAudio(String userId) => _run(userId, () => _post(PostUrl.allowAudio, {'identity': userId}));

  Future<void> stopAudio(String userId) => _run(userId, () => _post(PostUrl.stopAudio, {'identity': userId}));

  Future<void> revoke(Participant participant, PermissionType type) =>
      _run(participant.identity, () => _post(PostUrl.updateParticipant, type.revokePermissions(participant)));

  Future<void> grant(Participant participant, PermissionType type) =>
      _run(participant.identity, () => _post(PostUrl.updateParticipant, type.grantPermissions(participant)));

  Future<void> kick(String participant) => _run(participant, () => _post(PostUrl.kick, {'identity': participant}));

  //endregion
}
