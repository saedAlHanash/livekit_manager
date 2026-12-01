/// Response of [GetUrl.getSharingToken]: LiveKit credentials for a session code.
class SharingToken {
  SharingToken({required this.token, required this.url});

  final String token;
  final String url;

  bool get isValid => token.isNotEmpty && url.isNotEmpty;

  factory SharingToken.fromJson(Map<String, dynamic> json) {
    return SharingToken(token: (json['token'] ?? '').toString(), url: (json['url'] ?? '').toString());
  }

  Map<String, dynamic> toJson() => {'token': token, 'url': url};
}
