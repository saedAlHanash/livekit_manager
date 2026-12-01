// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Adaptive grid`
  String get adaptiveGrid {
    return Intl.message(
      'Adaptive grid',
      name: 'adaptiveGrid',
      desc: '',
      args: [],
    );
  }

  /// `Network error occurred`
  String get anErrorWithYourNetwork {
    return Intl.message(
      'Network error occurred',
      name: 'anErrorWithYourNetwork',
      desc: '',
      args: [],
    );
  }

  /// `and`
  String get and {
    return Intl.message('and', name: 'and', desc: '', args: []);
  }

  /// `Applause for the student`
  String get applauseForStudent {
    return Intl.message(
      'Applause for the student',
      name: 'applauseForStudent',
      desc: '',
      args: [],
    );
  }

  /// `april`
  String get april {
    return Intl.message('april', name: 'april', desc: '', args: []);
  }

  /// `Audiences`
  String get audiences {
    return Intl.message('Audiences', name: 'audiences', desc: '', args: []);
  }

  /// `august`
  String get august {
    return Intl.message('august', name: 'august', desc: '', args: []);
  }

  /// `Back`
  String get back {
    return Intl.message('Back', name: 'back', desc: '', args: []);
  }

  /// `Camera`
  String get camera {
    return Intl.message('Camera', name: 'camera', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Choral`
  String get choral {
    return Intl.message('Choral', name: 'choral', desc: '', args: []);
  }

  /// `Class members`
  String get classMembers {
    return Intl.message(
      'Class members',
      name: 'classMembers',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Connecting now, just a moment`
  String get connectingJustAMoment {
    return Intl.message(
      'Connecting now, just a moment',
      name: 'connectingJustAMoment',
      desc: '',
      args: [],
    );
  }

  /// `Connection timed out`
  String get connectionTimeOut {
    return Intl.message(
      'Connection timed out',
      name: 'connectionTimeOut',
      desc: '',
      args: [],
    );
  }

  /// `Course Registration Details`
  String get courseRegistrationDetails {
    return Intl.message(
      'Course Registration Details',
      name: 'courseRegistrationDetails',
      desc: '',
      args: [],
    );
  }

  /// `day`
  String get day {
    return Intl.message('day', name: 'day', desc: '', args: []);
  }

  /// `Deaf-blinding`
  String get deafblinding {
    return Intl.message(
      'Deaf-blinding',
      name: 'deafblinding',
      desc: '',
      args: [],
    );
  }

  /// `december`
  String get december {
    return Intl.message('december', name: 'december', desc: '', args: []);
  }

  /// `Disconnect`
  String get disconnect {
    return Intl.message('Disconnect', name: 'disconnect', desc: '', args: []);
  }

  /// `Disconnect and Ban`
  String get disconnectAndBan {
    return Intl.message(
      'Disconnect and Ban',
      name: 'disconnectAndBan',
      desc: '',
      args: [],
    );
  }

  /// `Done`
  String get done {
    return Intl.message('Done', name: 'done', desc: '', args: []);
  }

  /// `End`
  String get end {
    return Intl.message('End', name: 'end', desc: '', args: []);
  }

  /// `Enter Attendance`
  String get enterAttendance {
    return Intl.message(
      'Enter Attendance',
      name: 'enterAttendance',
      desc: '',
      args: [],
    );
  }

  /// `Enter Marks`
  String get enterMarks {
    return Intl.message('Enter Marks', name: 'enterMarks', desc: '', args: []);
  }

  /// `february`
  String get february {
    return Intl.message('february', name: 'february', desc: '', args: []);
  }

  /// `Grant permissions`
  String get grantPermissions {
    return Intl.message(
      'Grant permissions',
      name: 'grantPermissions',
      desc: '',
      args: [],
    );
  }

  /// `Grant Whiteboard Permission`
  String get grantWhiteboard {
    return Intl.message(
      'Grant Whiteboard Permission',
      name: 'grantWhiteboard',
      desc: '',
      args: [],
    );
  }

  /// `hour`
  String get hour {
    return Intl.message('hour', name: 'hour', desc: '', args: []);
  }

  /// `Required`
  String get is_required {
    return Intl.message('Required', name: 'is_required', desc: '', args: []);
  }

  /// `january`
  String get january {
    return Intl.message('january', name: 'january', desc: '', args: []);
  }

  /// `july`
  String get july {
    return Intl.message('july', name: 'july', desc: '', args: []);
  }

  /// `june`
  String get june {
    return Intl.message('june', name: 'june', desc: '', args: []);
  }

  /// `Listener`
  String get listener {
    return Intl.message('Listener', name: 'listener', desc: '', args: []);
  }

  /// `march`
  String get march {
    return Intl.message('march', name: 'march', desc: '', args: []);
  }

  /// `may`
  String get may {
    return Intl.message('may', name: 'may', desc: '', args: []);
  }

  /// `Mic`
  String get mic {
    return Intl.message('Mic', name: 'mic', desc: '', args: []);
  }

  /// `minute`
  String get minute {
    return Intl.message('minute', name: 'minute', desc: '', args: []);
  }

  /// `Month`
  String get month {
    return Intl.message('Month', name: 'month', desc: '', args: []);
  }

  /// `Mute`
  String get mute {
    return Intl.message('Mute', name: 'mute', desc: '', args: []);
  }

  /// `Mute all`
  String get muteAll {
    return Intl.message('Mute all', name: 'muteAll', desc: '', args: []);
  }

  /// `No`
  String get no {
    return Intl.message('No', name: 'no', desc: '', args: []);
  }

  /// `No participants with active video`
  String get noActiveVideoParticipants {
    return Intl.message(
      'No participants with active video',
      name: 'noActiveVideoParticipants',
      desc: '',
      args: [],
    );
  }

  /// `Please check your internet connection`
  String get noInternet {
    return Intl.message(
      'Please check your internet connection',
      name: 'noInternet',
      desc: '',
      args: [],
    );
  }

  /// `No participants with active video`
  String get noParticipantsWithActiveVideo {
    return Intl.message(
      'No participants with active video',
      name: 'noParticipantsWithActiveVideo',
      desc: '',
      args: [],
    );
  }

  /// `Notes`
  String get notes {
    return Intl.message('Notes', name: 'notes', desc: '', args: []);
  }

  /// `november`
  String get november {
    return Intl.message('november', name: 'november', desc: '', args: []);
  }

  /// `october`
  String get october {
    return Intl.message('october', name: 'october', desc: '', args: []);
  }

  /// `OK`
  String get ok {
    return Intl.message('OK', name: 'ok', desc: '', args: []);
  }

  /// `Oops!`
  String get oops {
    return Intl.message('Oops!', name: 'oops', desc: '', args: []);
  }

  /// `Please wait for content broadcast`
  String get pleaseWaitForContentBroadcast {
    return Intl.message(
      'Please wait for content broadcast',
      name: 'pleaseWaitForContentBroadcast',
      desc: '',
      args: [],
    );
  }

  /// `Reconnecting, please be patient`
  String get reconnectingPleaseWait {
    return Intl.message(
      'Reconnecting, please be patient',
      name: 'reconnectingPleaseWait',
      desc: '',
      args: [],
    );
  }

  /// `requested permission`
  String get requestedPermission {
    return Intl.message(
      'requested permission',
      name: 'requestedPermission',
      desc: '',
      args: [],
    );
  }

  /// `requested to leave the session`
  String get requestedToLeaveTheSession {
    return Intl.message(
      'requested to leave the session',
      name: 'requestedToLeaveTheSession',
      desc: '',
      args: [],
    );
  }

  /// `Resume User`
  String get resumeUser {
    return Intl.message('Resume User', name: 'resumeUser', desc: '', args: []);
  }

  /// `Revoke permissions`
  String get revokePermissions {
    return Intl.message(
      'Revoke permissions',
      name: 'revokePermissions',
      desc: '',
      args: [],
    );
  }

  /// `Revoke Whiteboard Permission`
  String get revokeWhiteboard {
    return Intl.message(
      'Revoke Whiteboard Permission',
      name: 'revokeWhiteboard',
      desc: '',
      args: [],
    );
  }

  /// `Screen`
  String get screen {
    return Intl.message('Screen', name: 'screen', desc: '', args: []);
  }

  /// `Scrollable grid`
  String get scrollableGrid {
    return Intl.message(
      'Scrollable grid',
      name: 'scrollableGrid',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get search {
    return Intl.message('Search', name: 'search', desc: '', args: []);
  }

  /// `seconds`
  String get second {
    return Intl.message('seconds', name: 'second', desc: '', args: []);
  }

  /// `See all`
  String get seeAll {
    return Intl.message('See all', name: 'seeAll', desc: '', args: []);
  }

  /// `See and hear`
  String get seeAndHear {
    return Intl.message('See and hear', name: 'seeAndHear', desc: '', args: []);
  }

  /// `Send`
  String get send {
    return Intl.message('Send', name: 'send', desc: '', args: []);
  }

  /// `september`
  String get september {
    return Intl.message('september', name: 'september', desc: '', args: []);
  }

  /// `Server side error`
  String get serverSideError {
    return Intl.message(
      'Server side error',
      name: 'serverSideError',
      desc: '',
      args: [],
    );
  }

  /// `Session ended, thank you`
  String get sessionEndedThankYou {
    return Intl.message(
      'Session ended, thank you',
      name: 'sessionEndedThankYou',
      desc: '',
      args: [],
    );
  }

  /// `Shared content`
  String get sharedContent {
    return Intl.message(
      'Shared content',
      name: 'sharedContent',
      desc: '',
      args: [],
    );
  }

  /// `Show correction scale`
  String get showCorrectionScale {
    return Intl.message(
      'Show correction scale',
      name: 'showCorrectionScale',
      desc: '',
      args: [],
    );
  }

  /// `Show Full Participants`
  String get showParticipants {
    return Intl.message(
      'Show Full Participants',
      name: 'showParticipants',
      desc: '',
      args: [],
    );
  }

  /// `Show Whiteboard`
  String get showWhiteboard {
    return Intl.message(
      'Show Whiteboard',
      name: 'showWhiteboard',
      desc: '',
      args: [],
    );
  }

  /// `Speaker`
  String get speaker {
    return Intl.message('Speaker', name: 'speaker', desc: '', args: []);
  }

  /// `Speaker focus`
  String get speakerFocus {
    return Intl.message(
      'Speaker focus',
      name: 'speakerFocus',
      desc: '',
      args: [],
    );
  }

  /// `Start Session`
  String get startSession {
    return Intl.message(
      'Start Session',
      name: 'startSession',
      desc: '',
      args: [],
    );
  }

  /// `Stop`
  String get stop {
    return Intl.message('Stop', name: 'stop', desc: '', args: []);
  }

  /// `Stop camera`
  String get stopCamera {
    return Intl.message('Stop camera', name: 'stopCamera', desc: '', args: []);
  }

  /// `Stop share screen`
  String get stopShareScreen {
    return Intl.message(
      'Stop share screen',
      name: 'stopShareScreen',
      desc: '',
      args: [],
    );
  }

  /// `Suspend User`
  String get suspendUser {
    return Intl.message(
      'Suspend User',
      name: 'suspendUser',
      desc: '',
      args: [],
    );
  }

  /// `Suspended`
  String get suspended {
    return Intl.message('Suspended', name: 'suspended', desc: '', args: []);
  }

  /// `Text copied to clipboard`
  String get textCopiedToClipboard {
    return Intl.message(
      'Text copied to clipboard',
      name: 'textCopiedToClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Try Again`
  String get tryAgain {
    return Intl.message('Try Again', name: 'tryAgain', desc: '', args: []);
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `Unmute all`
  String get unmuteAll {
    return Intl.message('Unmute all', name: 'unmuteAll', desc: '', args: []);
  }

  /// `User logged out`
  String get userLogout {
    return Intl.message(
      'User logged out',
      name: 'userLogout',
      desc: '',
      args: [],
    );
  }

  /// `Layout`
  String get viewTypes {
    return Intl.message('Layout', name: 'viewTypes', desc: '', args: []);
  }

  /// `Please wait for content broadcast`
  String get waitForContentBroadcast {
    return Intl.message(
      'Please wait for content broadcast',
      name: 'waitForContentBroadcast',
      desc: '',
      args: [],
    );
  }

  /// `Wants to join or get permission`
  String get wantsToJoinOrGetPermission {
    return Intl.message(
      'Wants to join or get permission',
      name: 'wantsToJoinOrGetPermission',
      desc: '',
      args: [],
    );
  }

  /// `Invalid phone number`
  String get wrongPhone {
    return Intl.message(
      'Invalid phone number',
      name: 'wrongPhone',
      desc: '',
      args: [],
    );
  }

  /// `Join`
  String get join {
    return Intl.message('Join', name: 'join', desc: '', args: []);
  }

  /// `Rejoin`
  String get rejoin {
    return Intl.message('Rejoin', name: 'rejoin', desc: '', args: []);
  }

  /// `Connection lost, reconnecting…`
  String get reconnecting {
    return Intl.message(
      'Connection lost, reconnecting…',
      name: 'reconnecting',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to disconnect?`
  String get disconnectConfirmMessage {
    return Intl.message(
      'Are you sure you want to disconnect?',
      name: 'disconnectConfirmMessage',
      desc: '',
      args: [],
    );
  }

  /// `No participants`
  String get noParticipants {
    return Intl.message(
      'No participants',
      name: 'noParticipants',
      desc: '',
      args: [],
    );
  }

  /// `Live session`
  String get liveSession {
    return Intl.message(
      'Live session',
      name: 'liveSession',
      desc: '',
      args: [],
    );
  }

  /// `{count} participants`
  String participantsCount(Object count) {
    return Intl.message(
      '$count participants',
      name: 'participantsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Microphone on`
  String get micOn {
    return Intl.message('Microphone on', name: 'micOn', desc: '', args: []);
  }

  /// `Microphone off`
  String get micOff {
    return Intl.message('Microphone off', name: 'micOff', desc: '', args: []);
  }

  /// `Camera on`
  String get cameraOn {
    return Intl.message('Camera on', name: 'cameraOn', desc: '', args: []);
  }

  /// `Camera off`
  String get cameraOff {
    return Intl.message('Camera off', name: 'cameraOff', desc: '', args: []);
  }

  /// `Sharing screen`
  String get sharingScreen {
    return Intl.message(
      'Sharing screen',
      name: 'sharingScreen',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect {name} from the session?`
  String confirmKickMessage(Object name) {
    return Intl.message(
      'Disconnect $name from the session?',
      name: 'confirmKickMessage',
      desc: '',
      args: [name],
    );
  }

  /// `Disconnect {name} and ban them from rejoining?`
  String confirmBanMessage(Object name) {
    return Intl.message(
      'Disconnect $name and ban them from rejoining?',
      name: 'confirmBanMessage',
      desc: '',
      args: [name],
    );
  }

  /// `Suspend all participants? They won't be able to speak or hear until resumed.`
  String get confirmSuspendAllMessage {
    return Intl.message(
      'Suspend all participants? They won\'t be able to speak or hear until resumed.',
      name: 'confirmSuspendAllMessage',
      desc: '',
      args: [],
    );
  }

  /// `Done`
  String get actionDone {
    return Intl.message('Done', name: 'actionDone', desc: '', args: []);
  }

  /// `Couldn't complete the action, try again`
  String get actionFailed {
    return Intl.message(
      'Couldn\'t complete the action, try again',
      name: 'actionFailed',
      desc: '',
      args: [],
    );
  }

  /// `Session management`
  String get managerConsole {
    return Intl.message(
      'Session management',
      name: 'managerConsole',
      desc: '',
      args: [],
    );
  }

  /// `Ready to join the session`
  String get readyToJoin {
    return Intl.message(
      'Ready to join the session',
      name: 'readyToJoin',
      desc: '',
      args: [],
    );
  }

  /// `Connecting to the session…`
  String get connectingNow {
    return Intl.message(
      'Connecting to the session…',
      name: 'connectingNow',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't connect to the session. Try again, and if it keeps failing, reopen the session from the platform.`
  String get connectFailed {
    return Intl.message(
      'Couldn\'t connect to the session. Try again, and if it keeps failing, reopen the session from the platform.',
      name: 'connectFailed',
      desc: '',
      args: [],
    );
  }

  /// `Server: {host}`
  String serverLabel(Object host) {
    return Intl.message(
      'Server: $host',
      name: 'serverLabel',
      desc: '',
      args: [host],
    );
  }

  /// `Speakers`
  String get speakers {
    return Intl.message('Speakers', name: 'speakers', desc: '', args: []);
  }

  /// `Allow to speak`
  String get allowToSpeak {
    return Intl.message(
      'Allow to speak',
      name: 'allowToSpeak',
      desc: '',
      args: [],
    );
  }

  /// `Speech`
  String get speech {
    return Intl.message('Speech', name: 'speech', desc: '', args: []);
  }

  /// `Silence`
  String get silence {
    return Intl.message('Silence', name: 'silence', desc: '', args: []);
  }

  /// `Make main view`
  String get makeMainView {
    return Intl.message(
      'Make main view',
      name: 'makeMainView',
      desc: '',
      args: [],
    );
  }

  /// `Suspend all`
  String get suspendAll {
    return Intl.message('Suspend all', name: 'suspendAll', desc: '', args: []);
  }

  /// `Resume all`
  String get resumeAll {
    return Intl.message('Resume all', name: 'resumeAll', desc: '', args: []);
  }

  /// `Group message`
  String get groupMessage {
    return Intl.message(
      'Group message',
      name: 'groupMessage',
      desc: '',
      args: [],
    );
  }

  /// `Write a message to the group`
  String get writeMessageToGroup {
    return Intl.message(
      'Write a message to the group',
      name: 'writeMessageToGroup',
      desc: '',
      args: [],
    );
  }

  /// `Message`
  String get message {
    return Intl.message('Message', name: 'message', desc: '', args: []);
  }

  /// `Managers`
  String get managers {
    return Intl.message('Managers', name: 'managers', desc: '', args: []);
  }

  /// `Select a participant to show here`
  String get selectParticipantToView {
    return Intl.message(
      'Select a participant to show here',
      name: 'selectParticipantToView',
      desc: '',
      args: [],
    );
  }

  /// `You left the session or the connection was lost`
  String get sessionDisconnected {
    return Intl.message(
      'You left the session or the connection was lost',
      name: 'sessionDisconnected',
      desc: '',
      args: [],
    );
  }

  /// `Requests`
  String get requests {
    return Intl.message('Requests', name: 'requests', desc: '', args: []);
  }

  /// `Session code`
  String get sessionCode {
    return Intl.message(
      'Session code',
      name: 'sessionCode',
      desc: '',
      args: [],
    );
  }

  /// `Enter the session code to join`
  String get enterSessionCode {
    return Intl.message(
      'Enter the session code to join',
      name: 'enterSessionCode',
      desc: '',
      args: [],
    );
  }

  /// `Turn on microphone`
  String get turnOnMic {
    return Intl.message(
      'Turn on microphone',
      name: 'turnOnMic',
      desc: '',
      args: [],
    );
  }

  /// `Turn off microphone`
  String get turnOffMic {
    return Intl.message(
      'Turn off microphone',
      name: 'turnOffMic',
      desc: '',
      args: [],
    );
  }

  /// `Turn on camera`
  String get turnOnCamera {
    return Intl.message(
      'Turn on camera',
      name: 'turnOnCamera',
      desc: '',
      args: [],
    );
  }

  /// `Turn off camera`
  String get turnOffCamera {
    return Intl.message(
      'Turn off camera',
      name: 'turnOffCamera',
      desc: '',
      args: [],
    );
  }

  /// `Share screen`
  String get shareScreen {
    return Intl.message(
      'Share screen',
      name: 'shareScreen',
      desc: '',
      args: [],
    );
  }

  /// `Screen sharing is not supported on mobile browsers`
  String get screenShareNotSupported {
    return Intl.message(
      'Screen sharing is not supported on mobile browsers',
      name: 'screenShareNotSupported',
      desc: '',
      args: [],
    );
  }

  /// `Leave`
  String get leave {
    return Intl.message('Leave', name: 'leave', desc: '', args: []);
  }

  /// `Start choral mode`
  String get startChoral {
    return Intl.message(
      'Start choral mode',
      name: 'startChoral',
      desc: '',
      args: [],
    );
  }

  /// `Stop choral mode`
  String get stopChoral {
    return Intl.message(
      'Stop choral mode',
      name: 'stopChoral',
      desc: '',
      args: [],
    );
  }

  /// `Show notes`
  String get showNotes {
    return Intl.message('Show notes', name: 'showNotes', desc: '', args: []);
  }

  /// `Hide notes`
  String get hideNotes {
    return Intl.message('Hide notes', name: 'hideNotes', desc: '', args: []);
  }

  /// `Clear notes`
  String get clearNotes {
    return Intl.message('Clear notes', name: 'clearNotes', desc: '', args: []);
  }

  /// `No requests or messages yet`
  String get noNotes {
    return Intl.message(
      'No requests or messages yet',
      name: 'noNotes',
      desc: '',
      args: [],
    );
  }

  /// `Dismiss`
  String get dismiss {
    return Intl.message('Dismiss', name: 'dismiss', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `Choose to speak`
  String get chooseToSpeak {
    return Intl.message(
      'Choose to speak',
      name: 'chooseToSpeak',
      desc: '',
      args: [],
    );
  }

  /// `Chosen to speak`
  String get chosenToSpeak {
    return Intl.message(
      'Chosen to speak',
      name: 'chosenToSpeak',
      desc: '',
      args: [],
    );
  }

  /// `More actions`
  String get moreActions {
    return Intl.message(
      'More actions',
      name: 'moreActions',
      desc: '',
      args: [],
    );
  }

  /// `Listen to this student`
  String get startListening {
    return Intl.message(
      'Listen to this student',
      name: 'startListening',
      desc: '',
      args: [],
    );
  }

  /// `Stop listening to this student`
  String get stopListening {
    return Intl.message(
      'Stop listening to this student',
      name: 'stopListening',
      desc: '',
      args: [],
    );
  }

  /// `You`
  String get you {
    return Intl.message('You', name: 'you', desc: '', args: []);
  }

  /// `Absent`
  String get absent {
    return Intl.message('Absent', name: 'absent', desc: '', args: []);
  }

  /// `{present}/{total} present`
  String presentCount(Object present, Object total) {
    return Intl.message(
      '$present/$total present',
      name: 'presentCount',
      desc: '',
      args: [present, total],
    );
  }

  /// `Waiting for students to join`
  String get waitingForStudents {
    return Intl.message(
      'Waiting for students to join',
      name: 'waitingForStudents',
      desc: '',
      args: [],
    );
  }

  /// `Paste the session token to join`
  String get enterSessionToken {
    return Intl.message(
      'Paste the session token to join',
      name: 'enterSessionToken',
      desc: '',
      args: [],
    );
  }

  /// `Session token`
  String get sessionToken {
    return Intl.message(
      'Session token',
      name: 'sessionToken',
      desc: '',
      args: [],
    );
  }

  /// `You were removed from the session`
  String get reasonRemoved {
    return Intl.message(
      'You were removed from the session',
      name: 'reasonRemoved',
      desc: '',
      args: [],
    );
  }

  /// `The session was closed`
  String get reasonRoomClosed {
    return Intl.message(
      'The session was closed',
      name: 'reasonRoomClosed',
      desc: '',
      args: [],
    );
  }

  /// `You joined the session from another window`
  String get reasonDuplicate {
    return Intl.message(
      'You joined the session from another window',
      name: 'reasonDuplicate',
      desc: '',
      args: [],
    );
  }

  /// `The connection was lost`
  String get reasonConnectionLost {
    return Intl.message(
      'The connection was lost',
      name: 'reasonConnectionLost',
      desc: '',
      args: [],
    );
  }

  /// `Pen`
  String get pen {
    return Intl.message('Pen', name: 'pen', desc: '', args: []);
  }

  /// `Eraser`
  String get eraser {
    return Intl.message('Eraser', name: 'eraser', desc: '', args: []);
  }

  /// `Move and zoom`
  String get panAndZoom {
    return Intl.message(
      'Move and zoom',
      name: 'panAndZoom',
      desc: '',
      args: [],
    );
  }

  /// `Zoom in`
  String get zoomIn {
    return Intl.message('Zoom in', name: 'zoomIn', desc: '', args: []);
  }

  /// `Zoom out`
  String get zoomOut {
    return Intl.message('Zoom out', name: 'zoomOut', desc: '', args: []);
  }

  /// `Reset view`
  String get resetView {
    return Intl.message('Reset view', name: 'resetView', desc: '', args: []);
  }

  /// `Thin`
  String get thin {
    return Intl.message('Thin', name: 'thin', desc: '', args: []);
  }

  /// `Medium`
  String get medium {
    return Intl.message('Medium', name: 'medium', desc: '', args: []);
  }

  /// `Thick`
  String get thick {
    return Intl.message('Thick', name: 'thick', desc: '', args: []);
  }

  /// `Add background`
  String get addBackground {
    return Intl.message(
      'Add background',
      name: 'addBackground',
      desc: '',
      args: [],
    );
  }

  /// `Clear board`
  String get clearBoard {
    return Intl.message('Clear board', name: 'clearBoard', desc: '', args: []);
  }

  /// `Clear everything on the board for everyone?`
  String get clearBoardConfirm {
    return Intl.message(
      'Clear everything on the board for everyone?',
      name: 'clearBoardConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Board settings`
  String get boardSettings {
    return Intl.message(
      'Board settings',
      name: 'boardSettings',
      desc: '',
      args: [],
    );
  }

  /// `Point buffer size: {size}`
  String bufferSize(Object size) {
    return Intl.message(
      'Point buffer size: $size',
      name: 'bufferSize',
      desc: '',
      args: [size],
    );
  }

  /// `Undo`
  String get undo {
    return Intl.message('Undo', name: 'undo', desc: '', args: []);
  }

  /// `View only`
  String get viewOnly {
    return Intl.message('View only', name: 'viewOnly', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
