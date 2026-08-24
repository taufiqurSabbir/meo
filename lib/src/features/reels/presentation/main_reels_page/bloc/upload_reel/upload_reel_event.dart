part of 'upload_reel_bloc.dart';


abstract class BaseUploadReelEvent extends Equatable {
  const BaseUploadReelEvent();

  @override
  List<Object?> get props => [];
}

class GetPreSignedUrlEvent extends BaseUploadReelEvent {
  final UploadReelParam param;

  const GetPreSignedUrlEvent(this.param);

  @override
  List<Object?> get props => [param];
}
class UploadFileToStorageEvent extends BaseUploadReelEvent {
  final UploadReelParam param;

  const UploadFileToStorageEvent(this.param);

  @override
  List<Object?> get props => [param];
}
class NotifyBackendEvent extends BaseUploadReelEvent {

  const NotifyBackendEvent();

  @override
  List<Object?> get props => [];
}
class PickVideoEvent extends BaseUploadReelEvent {
final BuildContext context;
// final CachedVideoPlayerController controller;
// final UploadReelParam param;
  const PickVideoEvent(this.context,
    //  this.controller
      );

  @override
  List<Object?> get props => [context,
    //controller
  ];
}
