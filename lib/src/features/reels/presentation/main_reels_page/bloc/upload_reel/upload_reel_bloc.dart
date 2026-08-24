import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:general/reels_viewer/reels_viewer.dart';
// import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_my_reels/get_my_reels_bloc.dart';
import 'package:general/src/features/reels/domain/use_case/upload_reel_use_case.dart';

part 'upload_reel_event.dart';
part 'upload_reel_state.dart';

class UploadReelBloc extends Bloc<BaseUploadReelEvent, UploadReelState> {
  final GetPreSignedUrlUseCase getPreSignedUrlUseCase;
  final UploadFileToStorageUseCase uploadFileToStorageUseCase;
  final NotifyBackendUseCase notifyBackendUseCase;

  UploadReelBloc(
    this.getPreSignedUrlUseCase,
    this.uploadFileToStorageUseCase,
    this.notifyBackendUseCase,
  ) : super(const UploadReelState()) {
    on<GetPreSignedUrlEvent>((event, emit) async {
      emit(state.copyWith(requestState: RequestState.loading));

      final result = await getPreSignedUrlUseCase(event.param.reel!);
      result.fold(
        (failure) => emit(
          state.copyWith(
            requestState: handleErrorResponse(failure),
            message: NetworkExceptions.getErrorMessage(failure),
          ),
        ),
        (success) {
          emit(
            state.copyWith(
              backendName: success['name'],
              preSignedUrl: success['upload_url'],
              descreption: event.param.description,
            ),
          );
          add(
            UploadFileToStorageEvent(
              UploadReelParam(
                backendName: success['name'],
                preSignedUrl: success['upload_url'],
                description: event.param.description,
                reel: event.param.reel,
              ),
            ),
          );
        },
      );
    });
    on<UploadFileToStorageEvent>((event, emit) async {
      final result = await uploadFileToStorageUseCase(event.param);
      result.fold(
        (failure) => emit(
          state.copyWith(
            requestState: handleErrorResponse(failure),
            message: NetworkExceptions.getErrorMessage(failure),
          ),
        ),
        (success) => add(const NotifyBackendEvent()),
      );
    });
    on<NotifyBackendEvent>((event, emit) async {
      final result = await notifyBackendUseCase(UploadReelParam(
          description: state.descreption, backendName: state.backendName));
      result.fold(
        (failure) => emit(
          state.copyWith(
            requestState: handleErrorResponse(failure),
            message: NetworkExceptions.getErrorMessage(failure),
          ),
        ),
        (success) {
          emit(
            state.copyWith(
              requestState: RequestState.loaded,
            ),
          );
          di<GetReelsBloc>()
              .add(LocalAddReelEvent(success.data as ReelsEntity));
        },
      );
    });
    on<PickVideoEvent>((event, emit) async {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final PlatformFile pickedFile = result.files.first;
      final File videoFile = File(pickedFile.path!);
      Navigator.pushNamed(
        event.context,
        Routes.addVideoScreen,
        arguments: SendVideoParam(video: videoFile, isReels: true),
      );
      // final int fileSize = videoFile.lengthSync();
      //
      // const maxSizeInBytes = 50 * 1024 * 1024;
      // if (fileSize > maxSizeInBytes) {
      //   Methods.showToast(event.context,
      //       isError: true, message: StringManager.largeVideo.tr());
      //   return;
      // } else {
      //
      //
      //   // emit(state.copyWith(reelVideo: videoFile));
      // }
    });
  }
}
