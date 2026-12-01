import 'package:http/http.dart' as http;
import 'package:lk_assistant/core/api_manager/api_service.dart';
import 'package:lk_assistant/core/api_manager/api_url.dart';
import 'package:lk_assistant/core/error/error_manager.dart';
import 'package:lk_assistant/core/extensions/extensions.dart';
import 'package:lk_assistant/features/home/data/response/sharing_token_response.dart';
import 'package:lk_assistant/generated/l10n.dart';
import 'package:m_cubit/abstraction.dart';

part 'sharing_token_state.dart';

/// Exchanges the session code typed on the join screen for LiveKit credentials.
/// Same request as before: GET Meeting/GetSharingToken?code=... on [sharingHostName].
class SharingTokenCubit extends MCubit<SharingTokenInitial> {
  SharingTokenCubit() : super(SharingTokenInitial.initial());

  Future<void> getToken(String code) async {
    emit(state.copyWith(statuses: .loading, request: code));

    final response = await APIService().callApi(
      type: .get,
      url: GetUrl.getSharingToken,
      query: {'code': code},
      additional: additionalConst,
      hostName: sharingHostName,
    );

    final data = SharingToken.fromJson(response.jsonBody);

    if (data.isValid) {
      emit(state.copyWith(statuses: .done, result: data));
    } else {
      emit(state.copyWith(statuses: .error, error: _errorMessage(response)));
    }
  }

  /// Network problems keep their own message; anything else means the code was not accepted
  /// (the backend answers unknown codes with a raw server error).
  String _errorMessage(http.Response response) {
    return switch (response.statusCode) {
      481 || 482 || 503 => ErrorManager.getApiError(response),
      _ => S().invalidSessionCode,
    };
  }
}
