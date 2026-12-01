import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:m_cubit/command.dart';

import 'package:livekit_manager/generated/l10n.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/core/api_manager/api_url.dart';
import 'package:livekit_manager/core/api_manager/helpers_api/log_api.dart';

const connectionTimeOut = Duration(seconds: 240);

final anError = http.Response(S().anErrorWithYourNetwork, 481);

final timeOut = http.Response(S().connectionTimeOut, 482);

const _chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
final _rnd = Random();

String getRandomString(int length) =>
    String.fromCharCodes(Iterable.generate(length, (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length))));

void fixQuery(Map<String, dynamic>? query) {
  query?.removeWhere((key, value) {
    if (value == null || value.toString().isEmpty) return true;

    if ((key.toLowerCase() == 'id' || key.contains('Id')) &&
        ((value is int && value == 0) || (value is String && value.isEmpty))) {
      return true;
    }

    return false;
  });

  query?.forEach((key, value) => query[key] = value.toString());
}

Map<String, String> fixFields(Map<String, dynamic>? fields) {
  fields?.removeWhere((key, value) {
    if (value == null || value.toString().isEmpty) return true;

    if ((key.toLowerCase() == 'id' || key.contains('Id')) &&
        ((value is int && value == 0) || (value is String && value.isEmpty))) {
      return true;
    }

    return false;
  });

  final mapStringString = <String, String>{};
  fields?.forEach((key, value) {
    mapStringString[key] = value.toString();
  });
  return mapStringString;
}

void fixBody(Map? body) {
  body?.removeWhere((key, value) {
    if (value == null || value.toString().isEmpty) return true;

    if (value is Map) {
      fixBody(value);
    }

    if (value is List<Map>) {
      for (var e in value) {
        fixBody(e);
      }
    }

    if ((key.toString().toLowerCase() == 'id' || key.toString().contains('Id')) &&
        ((value is int && value == 0) || (value is String && value.isEmpty))) {
      return true;
    }

    return false;
  });
}

void fixPath(String url, String? path) {
  if (path != null) url = '$url/$path';
}

Uri getUri({
  required String url,
  required ApiType type,
  Map<String, dynamic>? query,
  Map<String, dynamic>? body,
  String? path,
  String? hostName,
  String? additional,
}) {
  url = (additional ?? additionalConst) + url;

  if (path != null) url = '$url/$path';
  Uri uri;
  if ((hostName ?? baseUrl) == liveUrl) {
    uri = (baseUrl == localUrl)
        ? Uri.http(hostName ?? baseUrl, url, query)
        : Uri.https(hostName ?? baseUrl, url, query);
  } else {
    uri = (baseUrl == localUrl)
        ? Uri.http(hostName ?? baseUrl, url, query)
        : Uri.https(hostName ?? baseUrl, url, query);
  }

  logRequest(
    type: type,
    url: url,
    q: {}
      ..addAll(query ?? {})
      ..addAll(body ?? {}),
  );
  return uri;
}

final studentRecordFilter = FilterRequest(
  filters: {
    // 'studentRecordId': Filter(
    //   name: 'studentRecordId',
    //   val: AppProvider.studentRecordId,
    //   operation: FilterOperation.equals,
    // ),
  },
);
