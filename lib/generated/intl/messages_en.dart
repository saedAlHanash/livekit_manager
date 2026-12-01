// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(size) => "Point buffer size: ${size}";

  static String m1(name) => "Disconnect ${name} and ban them from rejoining?";

  static String m2(name) => "Disconnect ${name} from the session?";

  static String m3(count) => "${count} participants";

  static String m4(present, total) => "${present}/${total} present";

  static String m5(host) => "Server: ${host}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "absent": MessageLookupByLibrary.simpleMessage("Absent"),
    "actionDone": MessageLookupByLibrary.simpleMessage("Done"),
    "actionFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t complete the action, try again",
    ),
    "adaptiveGrid": MessageLookupByLibrary.simpleMessage("Adaptive grid"),
    "addBackground": MessageLookupByLibrary.simpleMessage("Add background"),
    "allowToSpeak": MessageLookupByLibrary.simpleMessage("Allow to speak"),
    "anErrorWithYourNetwork": MessageLookupByLibrary.simpleMessage(
      "Network error occurred",
    ),
    "and": MessageLookupByLibrary.simpleMessage("and"),
    "applauseForStudent": MessageLookupByLibrary.simpleMessage(
      "Applause for the student",
    ),
    "april": MessageLookupByLibrary.simpleMessage("april"),
    "audiences": MessageLookupByLibrary.simpleMessage("Audiences"),
    "august": MessageLookupByLibrary.simpleMessage("august"),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "boardSettings": MessageLookupByLibrary.simpleMessage("Board settings"),
    "bufferSize": m0,
    "camera": MessageLookupByLibrary.simpleMessage("Camera"),
    "cameraOff": MessageLookupByLibrary.simpleMessage("Camera off"),
    "cameraOn": MessageLookupByLibrary.simpleMessage("Camera on"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "chooseToSpeak": MessageLookupByLibrary.simpleMessage("Choose to speak"),
    "choral": MessageLookupByLibrary.simpleMessage("Choral"),
    "chosenToSpeak": MessageLookupByLibrary.simpleMessage("Chosen to speak"),
    "classMembers": MessageLookupByLibrary.simpleMessage("Class members"),
    "clearBoard": MessageLookupByLibrary.simpleMessage("Clear board"),
    "clearBoardConfirm": MessageLookupByLibrary.simpleMessage(
      "Clear everything on the board for everyone?",
    ),
    "clearNotes": MessageLookupByLibrary.simpleMessage("Clear notes"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmBanMessage": m1,
    "confirmKickMessage": m2,
    "confirmSuspendAllMessage": MessageLookupByLibrary.simpleMessage(
      "Suspend all participants? They won\'t be able to speak or hear until resumed.",
    ),
    "connectFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t connect to the session. Try again, and if it keeps failing, reopen the session from the platform.",
    ),
    "connectingJustAMoment": MessageLookupByLibrary.simpleMessage(
      "Connecting now, just a moment",
    ),
    "connectingNow": MessageLookupByLibrary.simpleMessage(
      "Connecting to the session…",
    ),
    "connectionTimeOut": MessageLookupByLibrary.simpleMessage(
      "Connection timed out",
    ),
    "courseRegistrationDetails": MessageLookupByLibrary.simpleMessage(
      "Course Registration Details",
    ),
    "day": MessageLookupByLibrary.simpleMessage("day"),
    "deafblinding": MessageLookupByLibrary.simpleMessage("Deaf-blinding"),
    "december": MessageLookupByLibrary.simpleMessage("december"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "disconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "disconnectAndBan": MessageLookupByLibrary.simpleMessage(
      "Disconnect and Ban",
    ),
    "disconnectConfirmMessage": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to disconnect?",
    ),
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "end": MessageLookupByLibrary.simpleMessage("End"),
    "enterAttendance": MessageLookupByLibrary.simpleMessage("Enter Attendance"),
    "enterMarks": MessageLookupByLibrary.simpleMessage("Enter Marks"),
    "enterSessionCode": MessageLookupByLibrary.simpleMessage(
      "Enter the session code to join",
    ),
    "enterSessionToken": MessageLookupByLibrary.simpleMessage(
      "Paste the session token to join",
    ),
    "eraser": MessageLookupByLibrary.simpleMessage("Eraser"),
    "february": MessageLookupByLibrary.simpleMessage("february"),
    "grantPermissions": MessageLookupByLibrary.simpleMessage(
      "Grant permissions",
    ),
    "grantWhiteboard": MessageLookupByLibrary.simpleMessage(
      "Grant Whiteboard Permission",
    ),
    "groupMessage": MessageLookupByLibrary.simpleMessage("Group message"),
    "hideNotes": MessageLookupByLibrary.simpleMessage("Hide notes"),
    "hour": MessageLookupByLibrary.simpleMessage("hour"),
    "is_required": MessageLookupByLibrary.simpleMessage("Required"),
    "january": MessageLookupByLibrary.simpleMessage("january"),
    "join": MessageLookupByLibrary.simpleMessage("Join"),
    "july": MessageLookupByLibrary.simpleMessage("july"),
    "june": MessageLookupByLibrary.simpleMessage("june"),
    "leave": MessageLookupByLibrary.simpleMessage("Leave"),
    "listener": MessageLookupByLibrary.simpleMessage("Listener"),
    "liveSession": MessageLookupByLibrary.simpleMessage("Live session"),
    "makeMainView": MessageLookupByLibrary.simpleMessage("Make main view"),
    "managerConsole": MessageLookupByLibrary.simpleMessage(
      "Session management",
    ),
    "managers": MessageLookupByLibrary.simpleMessage("Managers"),
    "march": MessageLookupByLibrary.simpleMessage("march"),
    "may": MessageLookupByLibrary.simpleMessage("may"),
    "medium": MessageLookupByLibrary.simpleMessage("Medium"),
    "message": MessageLookupByLibrary.simpleMessage("Message"),
    "mic": MessageLookupByLibrary.simpleMessage("Mic"),
    "micOff": MessageLookupByLibrary.simpleMessage("Microphone off"),
    "micOn": MessageLookupByLibrary.simpleMessage("Microphone on"),
    "minute": MessageLookupByLibrary.simpleMessage("minute"),
    "month": MessageLookupByLibrary.simpleMessage("Month"),
    "moreActions": MessageLookupByLibrary.simpleMessage("More actions"),
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "muteAll": MessageLookupByLibrary.simpleMessage("Mute all"),
    "no": MessageLookupByLibrary.simpleMessage("No"),
    "noActiveVideoParticipants": MessageLookupByLibrary.simpleMessage(
      "No participants with active video",
    ),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Please check your internet connection",
    ),
    "noNotes": MessageLookupByLibrary.simpleMessage(
      "No requests or messages yet",
    ),
    "noParticipants": MessageLookupByLibrary.simpleMessage("No participants"),
    "noParticipantsWithActiveVideo": MessageLookupByLibrary.simpleMessage(
      "No participants with active video",
    ),
    "notes": MessageLookupByLibrary.simpleMessage("Notes"),
    "november": MessageLookupByLibrary.simpleMessage("november"),
    "october": MessageLookupByLibrary.simpleMessage("october"),
    "ok": MessageLookupByLibrary.simpleMessage("OK"),
    "oops": MessageLookupByLibrary.simpleMessage("Oops!"),
    "panAndZoom": MessageLookupByLibrary.simpleMessage("Move and zoom"),
    "participantsCount": m3,
    "pen": MessageLookupByLibrary.simpleMessage("Pen"),
    "pleaseWaitForContentBroadcast": MessageLookupByLibrary.simpleMessage(
      "Please wait for content broadcast",
    ),
    "presentCount": m4,
    "readyToJoin": MessageLookupByLibrary.simpleMessage(
      "Ready to join the session",
    ),
    "reasonConnectionLost": MessageLookupByLibrary.simpleMessage(
      "The connection was lost",
    ),
    "reasonDuplicate": MessageLookupByLibrary.simpleMessage(
      "You joined the session from another window",
    ),
    "reasonRemoved": MessageLookupByLibrary.simpleMessage(
      "You were removed from the session",
    ),
    "reasonRoomClosed": MessageLookupByLibrary.simpleMessage(
      "The session was closed",
    ),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Connection lost, reconnecting…",
    ),
    "reconnectingPleaseWait": MessageLookupByLibrary.simpleMessage(
      "Reconnecting, please be patient",
    ),
    "rejoin": MessageLookupByLibrary.simpleMessage("Rejoin"),
    "requestedPermission": MessageLookupByLibrary.simpleMessage(
      "requested permission",
    ),
    "requestedToLeaveTheSession": MessageLookupByLibrary.simpleMessage(
      "requested to leave the session",
    ),
    "requests": MessageLookupByLibrary.simpleMessage("Requests"),
    "resetView": MessageLookupByLibrary.simpleMessage("Reset view"),
    "resumeAll": MessageLookupByLibrary.simpleMessage("Resume all"),
    "resumeUser": MessageLookupByLibrary.simpleMessage("Resume User"),
    "revokePermissions": MessageLookupByLibrary.simpleMessage(
      "Revoke permissions",
    ),
    "revokeWhiteboard": MessageLookupByLibrary.simpleMessage(
      "Revoke Whiteboard Permission",
    ),
    "screen": MessageLookupByLibrary.simpleMessage("Screen"),
    "screenShareNotSupported": MessageLookupByLibrary.simpleMessage(
      "Screen sharing is not supported on mobile browsers",
    ),
    "scrollableGrid": MessageLookupByLibrary.simpleMessage("Scrollable grid"),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "second": MessageLookupByLibrary.simpleMessage("seconds"),
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "seeAndHear": MessageLookupByLibrary.simpleMessage("See and hear"),
    "selectParticipantToView": MessageLookupByLibrary.simpleMessage(
      "Select a participant to show here",
    ),
    "send": MessageLookupByLibrary.simpleMessage("Send"),
    "september": MessageLookupByLibrary.simpleMessage("september"),
    "serverLabel": m5,
    "serverSideError": MessageLookupByLibrary.simpleMessage(
      "Server side error",
    ),
    "sessionCode": MessageLookupByLibrary.simpleMessage("Session code"),
    "sessionDisconnected": MessageLookupByLibrary.simpleMessage(
      "You left the session or the connection was lost",
    ),
    "sessionEndedThankYou": MessageLookupByLibrary.simpleMessage(
      "Session ended, thank you",
    ),
    "sessionToken": MessageLookupByLibrary.simpleMessage("Session token"),
    "shareScreen": MessageLookupByLibrary.simpleMessage("Share screen"),
    "sharedContent": MessageLookupByLibrary.simpleMessage("Shared content"),
    "sharingScreen": MessageLookupByLibrary.simpleMessage("Sharing screen"),
    "showCorrectionScale": MessageLookupByLibrary.simpleMessage(
      "Show correction scale",
    ),
    "showNotes": MessageLookupByLibrary.simpleMessage("Show notes"),
    "showParticipants": MessageLookupByLibrary.simpleMessage(
      "Show Full Participants",
    ),
    "showWhiteboard": MessageLookupByLibrary.simpleMessage("Show Whiteboard"),
    "silence": MessageLookupByLibrary.simpleMessage("Silence"),
    "speaker": MessageLookupByLibrary.simpleMessage("Speaker"),
    "speakerFocus": MessageLookupByLibrary.simpleMessage("Speaker focus"),
    "speakers": MessageLookupByLibrary.simpleMessage("Speakers"),
    "speech": MessageLookupByLibrary.simpleMessage("Speech"),
    "startChoral": MessageLookupByLibrary.simpleMessage("Start choral mode"),
    "startListening": MessageLookupByLibrary.simpleMessage(
      "Listen to this student",
    ),
    "startSession": MessageLookupByLibrary.simpleMessage("Start Session"),
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopCamera": MessageLookupByLibrary.simpleMessage("Stop camera"),
    "stopChoral": MessageLookupByLibrary.simpleMessage("Stop choral mode"),
    "stopListening": MessageLookupByLibrary.simpleMessage(
      "Stop listening to this student",
    ),
    "stopShareScreen": MessageLookupByLibrary.simpleMessage(
      "Stop share screen",
    ),
    "suspendAll": MessageLookupByLibrary.simpleMessage("Suspend all"),
    "suspendUser": MessageLookupByLibrary.simpleMessage("Suspend User"),
    "suspended": MessageLookupByLibrary.simpleMessage("Suspended"),
    "textCopiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "Text copied to clipboard",
    ),
    "thick": MessageLookupByLibrary.simpleMessage("Thick"),
    "thin": MessageLookupByLibrary.simpleMessage("Thin"),
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try Again"),
    "turnOffCamera": MessageLookupByLibrary.simpleMessage("Turn off camera"),
    "turnOffMic": MessageLookupByLibrary.simpleMessage("Turn off microphone"),
    "turnOnCamera": MessageLookupByLibrary.simpleMessage("Turn on camera"),
    "turnOnMic": MessageLookupByLibrary.simpleMessage("Turn on microphone"),
    "undo": MessageLookupByLibrary.simpleMessage("Undo"),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unmuteAll": MessageLookupByLibrary.simpleMessage("Unmute all"),
    "userLogout": MessageLookupByLibrary.simpleMessage("User logged out"),
    "viewOnly": MessageLookupByLibrary.simpleMessage("View only"),
    "viewTypes": MessageLookupByLibrary.simpleMessage("Layout"),
    "waitForContentBroadcast": MessageLookupByLibrary.simpleMessage(
      "Please wait for content broadcast",
    ),
    "waitingForStudents": MessageLookupByLibrary.simpleMessage(
      "Waiting for students to join",
    ),
    "wantsToJoinOrGetPermission": MessageLookupByLibrary.simpleMessage(
      "Wants to join or get permission",
    ),
    "writeMessageToGroup": MessageLookupByLibrary.simpleMessage(
      "Write a message to the group",
    ),
    "wrongPhone": MessageLookupByLibrary.simpleMessage("Invalid phone number"),
    "you": MessageLookupByLibrary.simpleMessage("You"),
    "zoomIn": MessageLookupByLibrary.simpleMessage("Zoom in"),
    "zoomOut": MessageLookupByLibrary.simpleMessage("Zoom out"),
  };
}
