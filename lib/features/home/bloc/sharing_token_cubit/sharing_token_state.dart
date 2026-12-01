part of 'sharing_token_cubit.dart';

class SharingTokenInitial extends AbstractState<SharingToken> {
  const SharingTokenInitial({required super.result, super.error, required super.request, super.statuses, super.id});

  factory SharingTokenInitial.initial() {
    return SharingTokenInitial(result: SharingToken.fromJson({}), request: '');
  }

  @override
  List<Object> get props => [
    statuses,
    result,
    error,
    if (request != null) request,
    if (id != null) id,
    if (filterRequest != null) filterRequest!,
  ];

  SharingTokenInitial copyWith({
    CubitStatuses? statuses,
    SharingToken? result,
    String? error,
    dynamic id,
    String? request,
  }) {
    return SharingTokenInitial(
      statuses: statuses ?? this.statuses,
      result: result ?? this.result,
      error: error ?? this.error,
      id: id ?? this.id,
      request: request ?? this.request,
    );
  }
}
