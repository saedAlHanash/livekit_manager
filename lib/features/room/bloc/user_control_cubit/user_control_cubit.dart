import 'dart:convert';

import 'package:flutter_background/flutter_background.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/api_manager/api_service.dart';
import 'package:livekit_manager/core/api_manager/api_url.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/features/room/data/request/message_request.dart';
import 'package:livekit_manager/features/room/data/request/update_participant_request.dart';
import 'package:m_cubit/abstraction.dart';
import 'package:m_cubit/util.dart';

part 'user_control_state.dart';

/// Teacher actions on students (backend `Index/*` calls) and on the local tracks.
/// Endpoints, hosts and request bodies are unchanged: they are shared with the other apps.
class UserControlCubit extends MCubit<UserControlInitial> {
  UserControlCubit() : super(UserControlInitial.initial());

  @override
  UserControlInitial get mState => state;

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
      hostName: lkUrl,
      additional: lkAdditional,
      url: url,
      type: .post,
      body: body,
    );
  }

  Map<String, dynamic> _body([Map<String, dynamic> extra = const {}]) => state.updateRequest.toJson()..addAll(extra);

  //endregion

  //region Room-wide actions

  Future<void> suspendAll() => _run(UserControlInitial.roomKey, () => _post(PostUrl.suspendAll, _body()));

  Future<void> resumeAll() => _run(UserControlInitial.roomKey, () => _post(PostUrl.resumeAll, _body()));

  Future<void> updateRoomMetaData(Map<String, dynamic> metaData, String roomId) => _run(
    UserControlInitial.roomKey,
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

  //region Local tracks

  void setLocalParticipant(LocalParticipant? localParticipant) {
    emit(state.copyWith(request: localParticipant));
  }

  Future<void> toggleLocalMic() async {
    if (state.localParticipant?.isMicrophoneEnabled() == true) {
      await stopLocalMic();
    } else {
      await startLocalMic();
    }
  }

  Future<void> stopLocalMic() async {
    await state.localParticipant?.setMicrophoneEnabled(false);
  }

  Future<void> startLocalMic() async {
    await state.localParticipant?.setMicrophoneEnabled(true);
  }

  Future<void> toggleLocalCamera() async {
    if (state.localParticipant?.isCameraEnabled() == true) {
      await stopLocalCamera();
    } else {
      await startLocalCamera();
    }
  }

  Future<void> stopLocalCamera() async {
    await state.localParticipant?.setCameraEnabled(false);
  }

  Future<void> startLocalCamera() async {
    await state.localParticipant?.setCameraEnabled(true);
  }

  Future<void> stopLocalScreenShare() async {
    await state.localParticipant?.setScreenShareEnabled(false);

    if (lkPlatformIs(PlatformType.android)) {
      try {
        await FlutterBackground.disableBackgroundExecution();
      } catch (error) {
        loggerObject.e('error disabling screen share: $error');
      }
    }
  }

  /// Same flow as before for every platform. The UI handles the parts that need a dialog:
  /// it picks [desktopSourceId] on desktop and blocks mobile web (not supported) before calling this.
  Future<void> startLocalScreenShare({String? desktopSourceId}) async {
    if (lkPlatformIsDesktop()) {
      if (desktopSourceId == null) return;
      try {
        final track = await LocalVideoTrack.createScreenShareTrack(
          ScreenShareCaptureOptions(sourceId: desktopSourceId, maxFrameRate: 15.0),
        );
        await state.localParticipant?.publishVideoTrack(track);
      } catch (e) {
        loggerObject.e('could not publish video: $e');
      }
      return;
    }

    if (lkPlatformIs(PlatformType.android)) {
      final hasCapturePermission = await Helper.requestCapturePermission();
      if (!hasCapturePermission) return;

      Future<void> requestBackgroundPermission([bool isRetry = false]) async {
        try {
          bool hasPermissions = await FlutterBackground.hasPermissions;
          if (!isRetry) {
            const androidConfig = FlutterBackgroundAndroidConfig(
              notificationTitle: 'Screen Sharing',
              notificationText: 'IMS app is sharing the screen.',
              notificationImportance: AndroidNotificationImportance.normal,
            );
            hasPermissions = await FlutterBackground.initialize(androidConfig: androidConfig);
          }
          if (hasPermissions && !FlutterBackground.isBackgroundExecutionEnabled) {
            await FlutterBackground.enableBackgroundExecution();
          }
        } catch (e) {
          loggerObject.e('could not publish video: $e');
          if (isRetry) return;
          return await Future.delayed(const Duration(seconds: 1), () => requestBackgroundPermission(true));
        }
      }

      await requestBackgroundPermission();
    }

    if (lkPlatformIsWebMobile()) return;

    await state.localParticipant?.setScreenShareEnabled(true, captureScreenAudio: true);
  }

  //endregion

  //region Remote audio (local only: what this teacher hears)

  Future<void> unsubscribeRemoteUserAudio(Participant participant) async {
    if (participant is! RemoteParticipant) return;
    for (var publication in participant.audioTrackPublications) {
      await publication.disable();
    }
  }

  Future<void> subscribeRemoteUserAudio(Participant participant) async {
    if (participant is! RemoteParticipant) return;
    for (var publication in participant.audioTrackPublications) {
      await publication.enable();
    }
  }

  Future<void> toggleRemoteUserAudio(List<Participant> participants) async {
    if (participants.isEmpty) return;

    final isAudioEnabled = participants.any((element) => element.isAudioEnabled);

    emit(state.copyWith(statuses: .loading));

    for (var p in participants) {
      if (isAudioEnabled) {
        await unsubscribeRemoteUserAudio(p);
      } else {
        await subscribeRemoteUserAudio(p);
      }
    }
    emit(state.copyWith(statuses: .done));
  }

  //endregion
}
