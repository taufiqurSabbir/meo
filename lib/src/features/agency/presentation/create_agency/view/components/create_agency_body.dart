part of 'package:general/src/features/agency/presentation/create_agency/view/create_agency_screen.dart';

class _CreateAgencyFormBody extends StatefulWidget {
  const _CreateAgencyFormBody();

  @override
  State<_CreateAgencyFormBody> createState() => _CreateAgencyFormBodyState();
}

class _CreateAgencyFormBodyState extends State<_CreateAgencyFormBody> {
  late final TextEditingController uuid,
      country,
      hosts,
      apps,
      email,
      phone,
      username,
      salary;

  // final ImagePicker _picker = ImagePicker();
  File? frontIdCard, backIdCard, video;
  late ValueNotifier<bool> searchContainerVisibleNotifier =
      ValueNotifier<bool>(false);

  @override
  initState() {
    // Todo: uncomment this line when it is needed
    // BlocProvider.of<AgencyBloc>(context).add(const AgencyReqInfoEvent());
    country = TextEditingController();
    uuid = TextEditingController();
    email = TextEditingController();
    phone = TextEditingController();
    apps = TextEditingController();
    hosts = TextEditingController();
    username = TextEditingController();
    salary = TextEditingController();
    searchContainerVisibleNotifier.value = false;
    super.initState();
  }

  @override
  void dispose() {
    uuid.dispose();
    email.dispose();
    phone.dispose();
    country.dispose();
    apps.dispose();
    hosts.dispose();
    username.dispose();
    salary.dispose();
    searchContainerVisibleNotifier.value = false;
    super.dispose();
  }

  void _clear() {
    uuid.clear();
    email.clear();
    phone.clear();
    country.clear();
    apps.clear();
    hosts.clear();
    username.clear();
    salary.clear();
    frontIdCard = null;
    backIdCard = null;
    video = null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AgencyBloc, AgencyState>(
      bloc: di<AgencyBloc>(),
      listener: (context, _) {
        if (_.state.isLoaded) {
          di<AgencyBloc>().add(AgencyReqInfoEvent(context: context));
        }
      },
      child: BlocConsumer<CreateAgencyBloc, CreateAgencyStates>(
        bloc: di<CreateAgencyBloc>(),
        listener: (context, state) {
          if (state is CreateAgencyStatesSuccess) {
            _clear();
            //  _showNotificationCreateAgency();
            BlocProvider.of<AgencyBloc>(context)
                .add(AgencyReqInfoEvent(context: context));
          }
          if (state is CreateAgencyStatesError) {
            Methods.showToast(
              context,
              message: state.message,
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: ScreenUtil().screenWidth,
                  padding: context.paddingSymmetric(
                    horizontal: 10,
                    vertical: 20,
                  ),
                  child: TextWidget(StringManager.agencyWarning.tr(),
                      overflow: TextOverflow.clip,
                      style: context.bodyMedium
                          .size(15)
                          .colorExt(const Color(0xFFF7C22D))),
                ),
                Padding(
                  padding: context.paddingSymmetric(
                    horizontal: 15,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      _CardColumnTextInputWidget(
                        controller: country,
                        title: StringManager.countryTitle.tr(),
                      ),
                      5.hBox,
                      _CardColumnTextInputWidget(
                        controller: uuid,
                        title: StringManager.userIdTitle.tr(),
                        inputType: TextInputType.number,
                        onChanged: (_) {
                          if (uuid.text.isNotEmpty) {
                            di<SearchBloc>().add(
                              SearchEvent(keyWord: uuid.text),
                            );
                            searchContainerVisibleNotifier.value = true;
                          }
                        },
                        onTap: () {
                          if (!searchContainerVisibleNotifier.value) {
                            searchContainerVisibleNotifier.value = true;
                          }
                        },
                        child: SearchContainerVisibility(
                          userID: uuid,
                          searchContainerVisibleNotifier:
                              searchContainerVisibleNotifier,
                        ),
                      ),
                      5.hBox,
                      _CardColumnTextInputWidget(
                        controller: hosts,
                        title: StringManager.hostsTitle.tr(),
                        inputType: TextInputType.number,
                      ),
                      5.hBox,
                      _CardColumnTextInputWidget(
                        controller: apps,
                        title: StringManager.appsTitle.tr(),
                      ),
                      5.hBox,
                      _CardRowTextInputWidget(
                        controller: phone,
                        inputType: TextInputType.phone,
                        title: StringManager.whatsAppTitle.tr(),
                      ),
                      5.hBox,
                      _CardRowTextInputWidget(
                        name: StringManager.optional.tr(),
                        controller: email,
                        inputType: TextInputType.emailAddress,
                        title: StringManager.email.tr(),
                      ),
                      5.hBox,
                      _CardRowTextInputWidget(
                        controller: username,
                        title: StringManager.agencyName.tr(),
                      ),
                      5.hBox,
                      _CardRowTextInputWidget(
                        controller: salary,
                        inputType: TextInputType.number,
                        title: StringManager.salaryTitle.tr(),
                      ),
                      30.hBox,
                      _buildMainButtonBody(state),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  BlocBuilder<AgencyBloc, AgencyState> _buildMainButtonBody(
    CreateAgencyStates state,
  ) {
    return BlocBuilder<AgencyBloc, AgencyState>(
      builder: (context, _) {
        return MainButton(
          onTap: () {
            if (_.requestInfo?.canCancelRequest == true) {
              showDialog(
                context: context,
                builder: (_) => AnimatedDialog(
                  title: StringManager.wantToCancelAgency.tr(),
                  onTap: () => BlocProvider.of<AgencyBloc>(context)
                      .add(CancelAgencyEvent(context: context)),
                ),
              );
              return;
            }
            if (
                //video == null ||
                // frontIdCard == null ||
                // backIdCard == null ||
                country.text.isEmpty ||
                    uuid.text.isEmpty ||
                    hosts.text.isEmpty ||
                    apps.text.isEmpty ||
                    phone.text.isEmpty ||
                    username.text.isEmpty ||
                    salary.text.isEmpty) {
              Methods.showToast(
                context,
                message: StringManager.enterEachInformation.tr(),
              );
            } else {
              if (_.requestInfo?.canMakeRequest == true) {
                context.read<CreateAgencyBloc>().add(
                      CreateAgencyEvent(
                        frontIdCard: frontIdCard,
                        backIdCard: backIdCard,
                        video: video,
                        phone: phone.text,
                        email: email.text,
                        country: country.text,
                        apps: apps.text,
                        username: username.text,
                        salary: int.parse(salary.text),
                        userId: int.parse(uuid.text),
                        count: int.parse(hosts.text),
                      ),
                    );
              } else {
                Methods.showToast(
                  context,
                  message: StringManager.cannotMakeRequest.tr(),
                );
              }
            }
          },
          title: _.requestInfo?.canCancelRequest == true
              ? StringManager.cancelAnAgency.tr()
              : StringManager.submitting.tr(),
          height: ScreenUtil().screenHeight * 0.065,
          width: ScreenUtil().screenWidth / 1.25,
          isLoading: state is CreateAgencyStatesLoading || _.state.isLoading,
          buttonColorList: ColorManager.mainColorList,
        );
      },
    );
  }

  // Future<void> _handleFileSelectionSheet({bool isFrontIdCard = true}) {
  //   return showModalBottomSheet(
  //     context: context,
  //     builder: (context) {
  //       return SizedBox(
  //         height: MediaQuery.sizeOf(context).height * 0.15,
  //         child: Padding(
  //           padding: context.paddingSymmetric(horizontal: 90, vertical: 30),
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: <Widget>[
  //               _IconButtonWidget(
  //                 icon: CupertinoIcons.camera,
  //                 title: StringManager.camera.tr(),
  //                 onPressed: () async {
  //                   final XFile? result, compressFile;
  //                   result =
  //                       await _picker.pickImage(source: ImageSource.camera);
  //                   if (result != null) {
  //                     if (context.mounted) Navigator.pop(context);
  //
  //                     compressFile =
  //                         await Methods().compressFile(xFile: result);
  //                     isFrontIdCard
  //                         ? frontIdCard = File(compressFile.path)
  //                         : backIdCard = File(compressFile.path);
  //
  //                     setState(() {});
  //                   }
  //                 },
  //               ),
  //               _IconButtonWidget(
  //                 icon: CupertinoIcons.photo,
  //                 title: StringManager.gallery.tr(),
  //                 onPressed: () async {
  //                   final XFile? result, compressFile;
  //                   result =
  //                       await _picker.pickImage(source: ImageSource.gallery);
  //                   if (result != null) {
  //                     if (context.mounted) Navigator.pop(context);
  //
  //                     compressFile =
  //                         await Methods().compressFile(xFile: result);
  //                     isFrontIdCard
  //                         ? frontIdCard = File(compressFile.path)
  //                         : backIdCard = File(compressFile.path);
  //
  //                     setState(() {});
  //                   }
  //                 },
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //     shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
  //     backgroundColor: Colors.white,
  //     isDismissible: true,
  //     elevation: 0.0,
  //   );
  // }
}
