import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/error/error_manager.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/util/shared_preferences.dart';
import 'package:m_cubit/abstraction.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:livekit_manager/core/api_manager/api_service.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/generated/assets.dart';
import 'package:livekit_manager/services/sounds_service.dart';
import 'package:livekit_manager/features/room/data/request/setting_message.dart';

part 'room_state.dart';

class RoomCubit extends MCubit<RoomInitial> {
  RoomCubit() : super(RoomInitial.initial());

  @override
  String get nameCache => 'roomNotes';

  @override
  String get filter => state.result.name ?? '';

  //region Setup & room events

  Future<void> getDataFromCache() async {
    final data = await getListCached(fromJson: SettingMessage.fromJson);
    emit(state.copyWith(raiseHands: data, id: state.notifyIndex + 1));
  }

  Future<void> initial() async {
    await Permission.microphone.request();
    await state.result.prepareConnection(state.url, state.token);
    state.result.addListener(_sortParticipants);
    setListeners();
  }

  void setListeners() {
    state.listener
      //end call
      ..on<RoomDisconnectedEvent>((e) {
        emit(state.copyWith(id: state.notifyIndex + 1));
      })
      //re sort list users
      // 🔹🔹 أحداث عامة للمشاركين (Participant Events)
      // هذا الحدث عام، يُطلق عند حدوث أي تغيير يخص المشاركين (اتصال، نشر، إلغاء نشر...).
      ..on<ParticipantEvent>((e) {
        // loggerObject.d(e.toString());
        _sortParticipants();
      })
      // 🔹🔹 عندما ينشر المستخدم المحلي (أنت) مسار جديد مثل الميكروفون أو الكاميرا.
      ..on<LocalTrackPublishedEvent>((e) => _sortParticipants())
      // 🔹🔹 عندما يقوم المستخدم المحلي بإلغاء نشر أحد المسارات الخاصة به (مثلاً أوقف الكاميرا).
      ..on<LocalTrackUnpublishedEvent>((e) => _sortParticipants())
      //
      // 🔸 أحداث تتعلق بالـ Tracks (المسارات)
      //
      // 🔹 عندما ينشر أحد المشاركين (غيرك) مسارًا جديدًا (كاميرا، ميكروفون...).
      ..on<TrackPublishedEvent>((e) async {})
      // 🔹 عندما يقوم أحد المشاركين بإلغاء نشر أحد المسارات الخاصة به.
      ..on<TrackUnpublishedEvent>((e) => (e) {})
      // 🔹🔹 عندما يشترك تطبيقك في مسار جديد من مشارك آخر (أصبح بإمكانك رؤيته/سماعه).
      ..on<TrackSubscribedEvent>((e) => _sortParticipants())
      // 🔹 إذا فشل الاشتراك في مسار معين بسبب خطأ (صلاحيات، شبكة...).
      // ..on<TrackSubscriptionExceptionEvent>((e) => _sortParticipants())
      // 🔹🔹 عندما يتم إلغاء الاشتراك في مسار (بسبب مغادرة المشارك أو أمر يدوي).
      ..on<TrackUnsubscribedEvent>((e) => _sortParticipants())
      // 🔹 عندما يتم كتم (mute) أحد المسارات سواء كان محلي أو من مشارك آخر.
      ..on<TrackMutedEvent>((e) {})
      // 🔹 عندما يتم إلغاء الكتم (unmute) عن المسار.
      ..on<TrackUnmutedEvent>((e) async {
        await SoundService.play(Assets.soundsNote);
      })
      // 🔹 عندما تتغير حالة تدفق البيانات لمسار معين (توقف مؤقت أو استئناف).
      // ..on<TrackStreamStateUpdatedEvent>((e) => _sortParticipants())
      // 🔹 عندما تتغير صلاحيات الاشتراك في المسار (هل يمكن الاشتراك به أم لا).
      ..on<TrackSubscriptionPermissionChangedEvent>((e) {})
      // 🔹 عندما يتم تحديث معالجة المسار (مثل فلتر الفيديو أو تحسين الجودة).
      // ..on<TrackProcessorUpdateEvent>((e) => _sortParticipants())
      //
      // 🔸 أحداث خاصة بالغرفة (Room Events)
      //
      // 🔹 عندما يتم الاتصال بالغرفة بنجاح.
      ..on<RoomConnectedEvent>((e) {})
      // 🔹 عندما تبدأ عملية إعادة الاتصال بعد انقطاع مفاجئ.
      ..on<RoomReconnectingEvent>((e) {})
      // 🔹 عندما تبدأ محاولة إعادة الاتصال فعليًا (محاولة أولى أو لاحقة).
      // ..on<RoomAttemptReconnectEvent>((e) => _sortParticipants())
      // 🔹 عندما تتم إعادة الاتصال بالغرفة بنجاح بعد انقطاع.
      ..on<RoomReconnectedEvent>((e) {})
      // 🔹 عندما يتم فصل الاتصال بالغرفة نهائيًا أو مغادرتها.
      ..on<RoomDisconnectedEvent>((e) {})
      // 🔹 عندما تتغير بيانات الغرفة (metadata) مثل الاسم أو الحالة.
      // ..on<RoomMetadataChangedEvent>((e) => _sortParticipants())
      // 🔹 عندما تتغير حالة التسجيل (Recording) للغرفة.
      // ..on<RoomRecordingStatusChanged>((e) => _sortParticipants())
      //
      // 🔸 أحداث خاصة بالمشاركين (Participants)
      //
      // 🔹 عندما تتغير الخصائص (Attributes) الخاصة بأحد المشاركين.
      // ..on<ParticipantAttributesChanged>((e) => _sortParticipants())
      // 🔹 عندما ينضم مشارك جديد إلى الغرفة.
      ..on<ParticipantConnectedEvent>((e) async {
        await SoundService.play(Assets.soundsAcceptRequest);
      })
      // 🔹 عندما يغادر أحد المشاركين الغرفة أو يفقد الاتصال.
      ..on<ParticipantDisconnectedEvent>((e) async {
        await SoundService.play(Assets.soundsDisconnectUser);
      })
      // 🔹 عندما يتم تحديث البيانات (metadata) الخاصة بأحد المشاركين.
      // ..on<ParticipantMetadataUpdatedEvent>((e) => _sortParticipants())
      // 🔹 عندما تتغير حالة المشارك (مثلاً من joining إلى active).
      // ..on<ParticipantStateUpdatedEvent>((e) => _sortParticipants())
      // 🔹 عندما تتغير جودة الاتصال لأحد المشاركين (ضعيفة، متوسطة، جيدة).
      // ..on<ParticipantConnectionQualityUpdatedEvent>((e) => _sortParticipants())
      // 🔹 عندما تتغير صلاحيات المشارك (مثل السماح بالنشر أو لا).
      ..on<ParticipantPermissionsUpdatedEvent>((e) {})
      // 🔹🔹 عندما يغيّر المشارك اسمه المعروض (display name).
      // ..on<ParticipantNameUpdatedEvent>((e) => _sortParticipants())
      // 🔹 عندما يتم استقبال بيانات (DataPacket) من أحد المشاركين (مثل رسالة أو إشارة تحكم).
      ..on<DataReceivedEvent>(
        (e) async {
          try {
            final message = SettingMessage.fromJson(jsonDecode(utf8.decode(e.data)));
            if (!message.toUserType.isManager) return;

            SoundService.play(Assets.soundsNote);
            switch (message.action) {
              case ManagerActions.requestPermission:
              case ManagerActions.requestToDisconnect:
              case ManagerActions.message:
              case ManagerActions.changeScreen:
                await addOrUpdateToCache(message);
            }
          } catch (err) {
            loggerObject.e('Failed to decode: $err');
          }
        },
      );
  }

  void _sortParticipants() {
    // List<Participant> userMediaTracks = [];
    List<Participant> screenTracks = [];

    for (var participant in state.result.remoteParticipants.values) {
      screenTracks.add(participant);
    }

    if (state.result.localParticipant != null) {
      screenTracks.add(state.result.localParticipant!);
    }
    screenTracks.sort(
      (a, b) {
        if (a.permissions.isSuspend != b.permissions.isSuspend) {
          return a.permissions.isSuspend ? 1 : -1;
        }
        return 0;
      },
    );

    // userMediaTracks.sort((a, b) {
    //   if (a.isSpeaking && b.isSpeaking) {
    //     return (a.audioLevel > b.audioLevel) ? -1 : 1;
    //   }
    //
    //   // last spoken at
    //   final aSpokeAt = a.lastSpokeAt?.millisecondsSinceEpoch ?? 0;
    //   final bSpokeAt = b.lastSpokeAt?.millisecondsSinceEpoch ?? 0;
    //
    //   if (aSpokeAt != bSpokeAt) return aSpokeAt > bSpokeAt ? -1 : 1;
    //
    //   // video on
    //   if (a.hasVideo != b.hasVideo) return a.hasVideo ? -1 : 1;
    //
    //   // joinedAt
    //   return a.joinedAt.millisecondsSinceEpoch - b.joinedAt.millisecondsSinceEpoch;
    // });

    final list = [
      ...screenTracks /*...userMediaTracks*/,
    ];

    emit(state.copyWith(participant: list, id: state.notifyIndex + 1));
  }

  //endregion

  //region Connection

  Future<void> connect() async {
    try {
      emit(state.copyWith(statuses: .loading));
      await state.result.connect(
        state.url,
        state.token,
        fastConnectOptions: FastConnectOptions(),
      );
      getDataFromCache();
      emit(state.copyWith(statuses: .done));
    } catch (e) {
      emit(state.copyWith(statuses: .error, error: e.toString()));
      showErrorFromApi(state);
      loggerObject.e(e);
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

  //region Data messages (LiveKit data channel)
  // Payloads must stay byte-compatible with the student / sharer apps.

  Future<void> _publish(SettingMessage message) async {
    await state.result.localParticipant?.publishData(message.toBytes);
  }

  /// Replies to a "request permission" note and removes it from the list.
  /// Granting the mic itself is a backend call: [UserControlCubit.allowToSpeak].
  void answerPermissionRequest(SettingMessage item, {required bool accepted}) {
    _publish(
      SettingMessage(
        id: item.id,
        toUserType: .user,
        toIdentity: item.id,
        action: .message,
        metadata: {
          'name': '',
          'message': accepted ? 'Accept your permission request' : 'rejected your permission request',
          'id': '',
        },
      ),
    );
    deleteFromCache(item.id);
  }

  /// Asks the sharer to show [participant] as the main view.
  void makeMainView(Participant participant) {
    _publish(
      SettingMessage(
        toIdentity: state.sharerId,
        action: .changeScreen,
        toUserType: .sharer,
        metadata: {
          'name': participant.name,
          if (participant.image.isNotEmpty) 'image': participant.image,
          'id': participant.identity,
        },
      ),
    );
  }

  //endregion

  //region Notes cache

  Future<void> addOrUpdateToCache(SettingMessage item) async {
    final listJson = await addOrUpdateDate([item]);
    if (listJson == null) return;
    final list = listJson.map((e) => SettingMessage.fromJson(e)).toList();
    emit(state.copyWith(raiseHands: list));
  }

  Future<void> deleteFromCache(String id) async {
    final listJson = await deleteDate([id]);
    if (listJson == null) return;
    loggerObject.w('id: $id, listJson: $listJson');
    final list = listJson.map((e) => SettingMessage.fromJson(e)).toList();
    emit(state.copyWith(raiseHands: list));
  }

  //endregion

  //region UI Methods

  void selectParticipant(String participantTrackId) {
    emit(state.copyWith(selectedUserId: participantTrackId));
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
