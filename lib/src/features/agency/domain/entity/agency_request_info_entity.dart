import 'package:equatable/equatable.dart';

class AgencyRequestInfoEntity extends Equatable {
  final bool canMakeRequest;
  final bool canCancelRequest;

  const AgencyRequestInfoEntity({
    required this.canMakeRequest,
    required this.canCancelRequest,
  });

  AgencyRequestInfoEntity copyWith({
    bool? canMakeRequest,
    bool? canCancelRequest,
  }) {
    return AgencyRequestInfoEntity(
      canMakeRequest: canMakeRequest ?? this.canMakeRequest,
      canCancelRequest: canCancelRequest ?? this.canCancelRequest,
    );
  }

  @override
  List<Object?> get props => [canMakeRequest, canCancelRequest];
}
