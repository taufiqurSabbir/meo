import 'package:general/src/features/reels/domain/entities/reel_comment_entity.dart';
import 'package:general/src/features/reels/domain/use_case/get_comments_use_case.dart';
import '../../../../../../core/index.dart';

part 'get_comments_event.dart';
part 'get_comments_state.dart';

class GetCommentsBloc extends Bloc<BaseGetCommentsEvent, GetCommentsState> {
  final GetCommentsUseCase getCommentsUseCase;

  GetCommentsBloc(this.getCommentsUseCase)
      : super(GetCommentsState(
          scrollControllerComments: ScrollController(),
        )) {
    on<GetCommentsEvent>((event, emit) async {
      if ( event.isLoading) {
        emit(state.copyWith(
          requestState: RequestState.loading,
        ));
      }

      final result = await getCommentsUseCase(event.param);

      result.fold(
        (left) => emit(state.copyWith(
          requestState: handleErrorResponse(left),
          errorMessage: NetworkExceptions.getErrorMessage(left),
        )),
        (right) {
        
          emit(state.copyWith(
            lastPage: right.paginates?.lastPage ?? 1,
            requestState:
                handleLoadedResponse<List<ReelCommentEntity>>(right.data),
            commentsList: handlePaginationResponse<ReelCommentEntity>(
              result: right.data,
              currentList: state.commentsList,
              currentPage: state.currentPage,
            ),
          ));
          if (event.param.reelId != state.reelId) {
            emit(state.copyWith(reelId: event.param.reelId));
          }
        },
      );
    });
    on<LocalAddCommentsEvent>((event, emit) async {
      final ReelCommentEntity newComment = ReelCommentEntity(
        comment: event.param.comment,
        commentTime: DateTime.now().toString(),
        userName: MyDataModel.getInstance().name,
        userProfilePic: MyDataModel.getInstance().profile?.image ?? '',
      );
      final comments = List.of(state.commentsList);
      comments.insert(0, newComment);
      emit(state.copyWith(
          commentsList: comments, requestState: RequestState.loaded));
    });

    on<AddListenerCommentEvent>(_addEventListenerComment);
    on<RemoveListenerCommentEvent>(_removeEventListenerComment);
  }

  void _addEventListenerComment(
    AddListenerCommentEvent event,
    Emitter<GetCommentsState> emit,
  ) {
    final scroll = state.scrollControllerComments
      ..addListener(() {
        _listenerComments(event.reelId);
      });
    emit(state.copyWith(scrollControllerComments: scroll));
  }

  void _removeEventListenerComment(
    RemoveListenerCommentEvent event,
    Emitter<GetCommentsState> emit,
  ) {
    final scroll = state.scrollControllerComments
      ..removeListener(() {
        _listenerComments(event.reelId);
      });
    emit(state.copyWith(
      scrollControllerComments: scroll,
      currentPage: 1,
      // reelId: "",
    ));
  }

  void _listenerComments(String reelId) {
    handleScrollListener(
      controller: state.scrollControllerComments,
      currentPage: state.currentPage,
      lastPage: state.lastPage,
      fun: () {
        final int currentPage = state.currentPage + 1;
        emit(state.copyWith(currentPage: currentPage));
        add(
          GetCommentsEvent(
            param: ReelParam(
              reelId: state.reelId,
              /// reelId,
              page: currentPage,
            ),
            isLoading: false,
          ),
        );
      },
    );
  }
}
