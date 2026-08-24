

part of 'agency_bloc.dart';


class AgencyState extends Equatable {
  final AgencyRequestInfoModel? requestInfo;
  final String? message;
  final RequestState state;


  const AgencyState({
    this.requestInfo,
    this.message='',
    this.state=RequestState.idle,

  });

  AgencyState copyWith({
    AgencyRequestInfoModel? requestInfo,
    String? message,

    RequestState? state,
  }) {
    return AgencyState(
      requestInfo: requestInfo ?? this.requestInfo,
      message: message ?? this.message,
      state: state ?? this.state,

    );
  }

  @override
  List<Object?> get props => [requestInfo, message, state, ];
}
