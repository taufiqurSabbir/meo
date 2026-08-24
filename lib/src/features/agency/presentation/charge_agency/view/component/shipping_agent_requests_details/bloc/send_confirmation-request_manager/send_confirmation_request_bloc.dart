import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/agency/agency.dart';

// Events
abstract class SendConfirmationRequestModelEvent extends Equatable {
  const SendConfirmationRequestModelEvent();

  @override
  List<Object?> get props => [];
}

class SendConfirmationRequestEvent extends SendConfirmationRequestModelEvent {
  final BuildContext context;
  final SendConfirmationRequestParam param;
  final TabController controller;

  const SendConfirmationRequestEvent({
    required this.context,
    required this.param,
    required this.controller,
  });

  @override
  List<Object?> get props => [context, param, controller];
}

// State
abstract class SendConfirmationRequestState extends Equatable {
  const SendConfirmationRequestState();

  @override
  List<Object?> get props => [];
}

class SendConfirmationRequestInitial extends SendConfirmationRequestState {}

class SendConfirmationRequestLoading extends SendConfirmationRequestState {}

class SendConfirmationRequestSuccess extends SendConfirmationRequestState {
  final String message;

  const SendConfirmationRequestSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class SendConfirmationRequestError extends SendConfirmationRequestState {
  final String message;

  const SendConfirmationRequestError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class SendConfirmationRequestBloc
    extends Bloc<SendConfirmationRequestModelEvent, SendConfirmationRequestState> {
  final SendTransferConfirmationRequestUC useCase;

  SendConfirmationRequestBloc({
    required this.useCase,
  }) : super(SendConfirmationRequestInitial()) {
    on<SendConfirmationRequestEvent>(_onSendConfirmation);
  }

  Future<void> _onSendConfirmation(
    SendConfirmationRequestEvent event,
    Emitter<SendConfirmationRequestState> emit,
  ) async {
    emit(SendConfirmationRequestLoading());
    showCustomLoadingDialog(event.context);

    final result = await useCase(event.param);
    Navigator.pop(event.context);

    result.fold(
      (failure) {
        final errorMsg = NetworkExceptions.getErrorMessage(failure);
        Methods.showToast(event.context, message: errorMsg, isError: true);
        emit(SendConfirmationRequestError(errorMsg));
      },
      (success) {
        Methods.showToast(event.context, message: success.message ?? "Success", isError: false);
        
        // Move item to transferred list
        di<GetShippingAgentsRequestsBloc>().add(ConfirmRequestLocalEvent(id: event.param.requestId));
        event.controller.animateTo(3);
        
        emit(SendConfirmationRequestSuccess(success.message ?? "Success"));
      },
    );
  }
}
