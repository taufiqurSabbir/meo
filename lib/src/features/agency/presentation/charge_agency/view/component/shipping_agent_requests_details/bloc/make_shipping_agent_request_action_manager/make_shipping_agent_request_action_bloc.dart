import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/agency/agency.dart';

// Events
abstract class MakeShippingAgentRequestActionEvent extends Equatable {
  const MakeShippingAgentRequestActionEvent();

  @override
  List<Object?> get props => [];
}

class ShippingAgentRequestActionEvent extends MakeShippingAgentRequestActionEvent {
  final BuildContext context;
  final ShippingAgentRequestActionParam param;
  final TabController controller;

  const ShippingAgentRequestActionEvent({
    required this.context,
    required this.param,
    required this.controller,
  });

  @override
  List<Object?> get props => [context, param, controller];
}

// State
abstract class MakeShippingAgentRequestActionState extends Equatable {
  const MakeShippingAgentRequestActionState();

  @override
  List<Object?> get props => [];
}

class MakeShippingAgentRequestActionInitial extends MakeShippingAgentRequestActionState {}

class MakeShippingAgentRequestActionLoading extends MakeShippingAgentRequestActionState {}

class MakeShippingAgentRequestActionSuccess extends MakeShippingAgentRequestActionState {
  final String message;

  const MakeShippingAgentRequestActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class MakeShippingAgentRequestActionError extends MakeShippingAgentRequestActionState {
  final String message;

  const MakeShippingAgentRequestActionError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class MakeShippingAgentRequestActionBloc
    extends Bloc<MakeShippingAgentRequestActionEvent, MakeShippingAgentRequestActionState> {
  final MakeShippingAgentRequestActionUC shippingAgentRequestActionUseCase;

  MakeShippingAgentRequestActionBloc({
    required this.shippingAgentRequestActionUseCase,
  }) : super(MakeShippingAgentRequestActionInitial()) {
    on<ShippingAgentRequestActionEvent>(_onAction);
  }

  Future<void> _onAction(
    ShippingAgentRequestActionEvent event,
    Emitter<MakeShippingAgentRequestActionState> emit,
  ) async {
    emit(MakeShippingAgentRequestActionLoading());
    showCustomLoadingDialog(event.context);

    final result = await shippingAgentRequestActionUseCase(event.param);
    Navigator.pop(event.context);

    result.fold(
      (failure) {
        final errorMsg = NetworkExceptions.getErrorMessage(failure);
        Methods.showToast(event.context, message: errorMsg, isError: true);
        emit(MakeShippingAgentRequestActionError(errorMsg));
      },
      (success) {
        Methods.showToast(event.context, message: success.message ?? "Success", isError: false);
        
        // Update local requests details state
        if (event.param.actionType == "1") {
          // Accepted
          di<GetShippingAgentsRequestsBloc>().add(AcceptRequestLocalEvent(id: event.param.requestId));
          event.controller.animateTo(1);
        } else {
          // Declined/Rejected
          di<GetShippingAgentsRequestsBloc>().add(RejectRequestLocalEvent(id: event.param.requestId));
          event.controller.animateTo(2);
        }
        
        emit(MakeShippingAgentRequestActionSuccess(success.message ?? "Success"));
      },
    );
  }
}
