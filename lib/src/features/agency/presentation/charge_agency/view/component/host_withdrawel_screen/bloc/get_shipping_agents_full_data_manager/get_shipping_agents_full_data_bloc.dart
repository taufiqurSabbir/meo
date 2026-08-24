import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/agency/agency.dart';

// Events
abstract class GetShippingAgentsFullDataModelEvent extends Equatable {
  const GetShippingAgentsFullDataModelEvent();

  @override
  List<Object?> get props => [];
}

class GetAgentsFullData extends GetShippingAgentsFullDataModelEvent {
  final FetchShippingAgentsFullDataModelParam? param;
  final bool isFirstLoading;

  const GetAgentsFullData({
    this.param,
    this.isFirstLoading = false,
  });

  @override
  List<Object?> get props => [param, isFirstLoading];
}

class SelectCountry extends GetShippingAgentsFullDataModelEvent {
  final CountryEntity? country;

  const SelectCountry({this.country});

  @override
  List<Object?> get props => [country];
}

class SelectPayment extends GetShippingAgentsFullDataModelEvent {
  final PaymentsGetwaysEntity? paymentMethod;

  const SelectPayment({this.paymentMethod});

  @override
  List<Object?> get props => [paymentMethod];
}

class ClearSelection extends GetShippingAgentsFullDataModelEvent {
  const ClearSelection();
}

// State
class GetShippingAgentsFullDataModelState extends Equatable {
  final RequestState status;
  final String message;
  final List<ShippingAgentsFullDataEntity>? data;
  final CountryEntity? selectedCountry;
  final PaymentsGetwaysEntity? selectedPayment;

  const GetShippingAgentsFullDataModelState({
    this.status = RequestState.idle,
    this.message = '',
    this.data,
    this.selectedCountry,
    this.selectedPayment,
  });

  GetShippingAgentsFullDataModelState copyWith({
    RequestState? status,
    String? message,
    List<ShippingAgentsFullDataEntity>? data,
    CountryEntity? selectedCountry,
    PaymentsGetwaysEntity? selectedPayment,
  }) {
    return GetShippingAgentsFullDataModelState(
      status: status ?? this.status,
      message: message ?? this.message,
      data: data ?? this.data,
      selectedCountry: selectedCountry ?? this.selectedCountry,
      selectedPayment: selectedPayment ?? this.selectedPayment,
    );
  }

  @override
  List<Object?> get props => [status, message, data, selectedCountry, selectedPayment];
}

// Bloc
class GetShippingAgentsFullDataModelBloc
    extends Bloc<GetShippingAgentsFullDataModelEvent, GetShippingAgentsFullDataModelState> {
  final GetShippingAgentsFullDataUC getShippingAgentsFullDataModel;

  GetShippingAgentsFullDataModelBloc({
    required this.getShippingAgentsFullDataModel,
  }) : super(const GetShippingAgentsFullDataModelState()) {
    on<GetAgentsFullData>(_onGetAgentsFullData);
    on<SelectCountry>(_onSelectCountry);
    on<SelectPayment>(_onSelectPayment);
    on<ClearSelection>(_onClearSelection);
  }

  Future<void> _onGetAgentsFullData(
    GetAgentsFullData event,
    Emitter<GetShippingAgentsFullDataModelState> emit,
  ) async {
    if (event.isFirstLoading) {
      emit(state.copyWith(status: RequestState.loading));
    }
    
    // Build parameters based on selected country and payment
    final countryId = state.selectedCountry?.id;
    final paymentId = state.selectedPayment?.id;

    final param = event.param ?? FetchShippingAgentsFullDataModelParam(
      countryId: countryId,
      paymentId: paymentId,
    );

    final result = await getShippingAgentsFullDataModel(param);
    result.fold(
      (failure) => emit(state.copyWith(
        status: RequestState.error,
        message: NetworkExceptions.getErrorMessage(failure),
      )),
      (response) => emit(state.copyWith(
        status: RequestState.loaded,
        data: response.data,
      )),
    );
  }

  void _onSelectCountry(
    SelectCountry event,
    Emitter<GetShippingAgentsFullDataModelState> emit,
  ) {
    emit(state.copyWith(selectedCountry: event.country));
    add(GetAgentsFullData(
      param: FetchShippingAgentsFullDataModelParam(
        countryId: event.country?.id,
        paymentId: state.selectedPayment?.id,
      ),
    ));
  }

  void _onSelectPayment(
    SelectPayment event,
    Emitter<GetShippingAgentsFullDataModelState> emit,
  ) {
    emit(state.copyWith(selectedPayment: event.paymentMethod));
    add(GetAgentsFullData(
      param: FetchShippingAgentsFullDataModelParam(
        countryId: state.selectedCountry?.id,
        paymentId: event.paymentMethod?.id,
      ),
    ));
  }

  void _onClearSelection(
    ClearSelection event,
    Emitter<GetShippingAgentsFullDataModelState> emit,
  ) {
    emit(const GetShippingAgentsFullDataModelState());
  }
}
