import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/loading_dialog_widget.dart';
import 'package:general/src/features/agency/agency.dart';
import 'package:general/src/features/agency/domain/entity/form_entity.dart';
import 'package:general/src/features/agency/domain/use_case/fetch_form_uc.dart';

part 'agency_search_event.dart';

part 'agency_search_state.dart';

class AgencySearchBloc extends Bloc<BaseAgencySearchEvent, AgencySearchState> {
  final AgencySearchUC agencySearchUC;
  final FetchFormUc fetchFormUc;
  String _latestQuery = '';

  AgencySearchBloc({
    required this.agencySearchUC,
    required this.fetchFormUc,
  }) : super(const AgencySearchState()) {
    on<FetchFixedAgencyEvent>(
      (event, emit) async {
        emit(state.copyWith(state: RequestState.loading));

        final result = await agencySearchUC(event.id);
        result.fold(
          (left) {
            emit(state.copyWith(
              state: RequestState.error,
              error: NetworkExceptions.getErrorMessage(left),
            ));
          },
          (right) {
            emit(
              state.copyWith(
                state: RequestState.loaded,
                agencySearchModel: right.data,
              ),
            );
          },
        );
      },
    );

    on<FetchFormListEvent>(
      (event, emit) async {
        showCustomLoadingDialog(event.context);
        emit(state.copyWith(formListState: RequestState.loading));

        final result = await fetchFormUc(event.type);
        result.fold(
          (left) {
            Navigator.pop(event.context);
            emit(
              state.copyWith(
                formListState:
                    RequestState.error /* handleErrorResponse( left) */,
                formListError: NetworkExceptions.getErrorMessage(left),
              ),
            );
          },
          (right) {
            Navigator.pop(event.context);
            if (right.data?.isNotEmpty == true) {
              final FormEntity? formEntity = right.data?.first;

              if (formEntity?.formType == "host_agency") {
                final token = Methods.getUserToken();
                final lang = Methods.getLang();

                final baseUrl = EndPoints.domainURL + (formEntity?.link ?? "");

                final uri = Uri.parse(baseUrl).replace(queryParameters: {
                  ...Uri.parse(baseUrl).queryParameters,
                  'token': token,
                  'lang': lang,
                });

                Methods.printLog("final_uri ------> ${uri.toString()}");

                Navigator.pushNamed(
                  event.context,
                  Routes.webViewEvents,
                  arguments: {
                    'url': uri.toString(),
                    'type': 'events',
                  },
                );
              }
            }
            emit(
              state.copyWith(
                formListState: RequestState
                    .loaded /* handleLoadedResponse<List<FormEntity>>(right.data) */,
                formListEntity: right.data,
              ),
            );
          },
        );
      },
    );

    on<FetchRegularAgencyEvent>((event, emit) async {
      _latestQuery = event.id;
      final currentSearchId = event.id;

      emit(state.copyWith(agencyState: RequestState.loading));

      final result = await agencySearchUC(currentSearchId);

      if (_latestQuery != currentSearchId) {
        return;
      }

      result.fold(
        (left) {
          emit(state.copyWith(
            agencyState: RequestState.error,
            error: NetworkExceptions.getErrorMessage(left),
          ));
        },
        (right) {
          emit(state.copyWith(
            agencyState: RequestState.loaded,
            agencyModel: right.data,
          ));
        },
      );
    });
    on<ResetAgencyEvent>(
      (event, emit) async {
        emit(
          state.copyWith(
            agencyModel: AgencySearchModel(),
            agencyState: RequestState.idle,
            error: null,
          ),
        );
      },
    );
  }
}
