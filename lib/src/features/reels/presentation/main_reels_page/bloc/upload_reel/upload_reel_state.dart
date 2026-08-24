part of 'upload_reel_bloc.dart';


class UploadReelState extends Equatable {
  final RequestState requestState;
  final File? reelVideo;
  final String? message;
  final String? backendName;
  final String? preSignedUrl;
  final String? descreption;

  const UploadReelState({
    this.requestState = RequestState.idle,
    this.message,
    this.backendName,
    this.preSignedUrl,
    this.descreption,
    this.reelVideo,
  });

  UploadReelState copyWith({
    RequestState? requestState,
    String? message,
    String? backendName,
    String? preSignedUrl,
    String? descreption,
    File? reelVideo,
  }) {
    return UploadReelState(
      requestState: requestState ?? this.requestState,
      message: message ?? this.message,
      backendName: backendName ?? this.backendName,
      preSignedUrl: preSignedUrl ?? this.preSignedUrl,
      descreption: descreption ?? this.descreption,
      reelVideo: reelVideo ?? this.reelVideo,
    );
  }

  @override
  List<Object?> get props =>
      [
        requestState,
        message ?? '',
        backendName ?? '',
        preSignedUrl ?? '',
        descreption ?? '',
        reelVideo
      ];
}

