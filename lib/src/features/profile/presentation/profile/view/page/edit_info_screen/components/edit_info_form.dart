part of '../edit_profile_screen.dart';

class EditInfoForm extends StatelessWidget {
  final MyDataEntity data;

  const EditInfoForm({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EditInformationBloc, EditInformationState>(
      bloc: di<EditInformationBloc>(),
      builder: (context, state) {
        return Form(
          key: key,
          child: SingleChildScrollView(
            child: SizedBox(
              height: ScreenUtil().screenHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      di<EditInformationBloc>().add(AssignInformationEvent());
                      showDialog(
                        context: context,
                        builder: (_) => AnimatedDialog(
                          titleDivider: false,
                          isHideConfirm: true,
                          isUpdateDialog: false,
                          horizontalPadding: 45.w,
                          child: const _SelectImageDialog(
                            title: "",
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: context.paddingSymmetric(
                          horizontal: 10, vertical: 20),
                      margin: context.paddingSymmetric(
                        horizontal: 15,
                      ),
                      decoration: BoxDecoration(
                        color: ColorManager.white,
                        borderRadius: 10.radius,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextWidget(
                              StringManager.changeProfilephoto.tr(),
                              style: context.bodyMedium
                                  .size(16)
                                  .colorExt(ColorManager.blackColor),
                            ),
                          ),
                          5.wBox,
                          PickImageBody(
                            image: data.profile?.image ?? '',
                            bloc: di<EditInformationBloc>(),
                          ),
                          10.wBox,
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 18,
                          )
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        context.paddingSymmetric(vertical: 10, horizontal: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RowEditInfo(
                          title: data.name,
                          isNeedTranslation: false,
                          hasTrailing: true,
                          subtitle: StringManager.username.tr(),
                          onTap: () {
                            di<EditInformationBloc>()
                                .add(AssignInformationEvent());
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(16.0)),
                              ),
                              builder: (context) => EditInfoScreen(
                                  params: EditProfileParameter(
                                content: '${data.name}',
                                isUsername: true,
                              )),
                            );
                            //   Navigator.pushNamed(
                            //   context,
                            //   Routes.editProfileNameOrBio,
                            //   arguments: EditProfileParameter(
                            //     content: '${data.name}',
                            //     isUsername: true,
                            //   ),
                            // );
                          },
                          trailing: '${data.name}',
                        ),
                        10.hBox,
                        _RowEditInfo(
                          title: data.profile?.gender == 1
                              ? StringManager.male.tr()
                              : data.profile?.gender == 0
                                  ? StringManager.female.tr()
                                  : '',
                          subtitle: StringManager.gender.tr(),
                          hasTrailing: true,
                          onTap: () {
                            Methods.showCupertinoGenderPicker(
                              context: context,
                              onChanged: (value) {
                                di<EditInformationBloc>()
                                    .add(SelectedGenderEvent(
                                  gender: value == 0
                                      ? StringManager.male.tr()
                                      : StringManager.female.tr(),
                                ));
                              },
                            );
                          },
                        ),
                        10.hBox,
                        _RowEditInfo(
                          hasTrailing: true,
                          title: data.profile?.birthday ?? '',
                          onTap: () {
                            di<EditInformationBloc>()
                                .add(AssignInformationEvent());

                            DateTime selectedDateTime = data
                                            .profile?.birthday ==
                                        null ||
                                    data.profile?.birthday == ''
                                ? DateTime.now()
                                : DateTime.parse('${data.profile?.birthday}');

                            Methods.showCupertinoDatePicker(
                              context: context,
                              initialDateTime: selectedDateTime,
                              onConfirm: () {
                                final formattedDate = DateFormat('yyyy-MM-dd')
                                    .format(selectedDateTime);
                                if (Methods.isUserUnder18(selectedDateTime)) {
                                  Methods.showToast(
                                    context,
                                    message: StringManager.userUnder18.tr(),
                                    isError: true,
                                  );
                                } else {
                                  di<EditInformationBloc>().add(
                                    EditInformationEvent(date: formattedDate),
                                  );
                                }

                                Navigator.pop(context);
                              },
                              onDateTimeChanged: (value) {
                                selectedDateTime = value;
                              },
                            );
                          },
                          subtitle: StringManager.birthDay.tr(),
                        ),
                        10.hBox,
                        BlocBuilder<CountriesBloc, CountriesState>(
                          bloc: di<CountriesBloc>(),
                          builder: (context, state) {
                            return _RowEditInfo(
                              isFlagIcon: true,
                              hasTrailing: true,
                              title: MyDataModel.getInstance().country?.photo ??
                                  '',
                              onTap: () {},
                              // onTap: () {
                              //   state.countryEntity == null
                              //       ? di<CountriesBloc>().add(
                              //           SelectedCountryEvent(
                              //             countryId: '',
                              //             countryEntity: state.countries[0],
                              //           ),
                              //         )
                              //       : null;
                              //   Methods.showCupertinoCountriesPicker(
                              //     context: context,
                              //     isFirstOpen: true,
                              //     onChanged: (_) {
                              //       if (state.countries[_].id != null) {
                              //         CountriesScreen.countryId.value =
                              //             state.countries[_].id;
                              //       }
                              //       di<CountriesBloc>().add(
                              //         SelectedCountryEvent(
                              //           countryId: '',
                              //           countryEntity: state.countries[_],
                              //         ),
                              //       );
                              //     },
                              //     children: List.generate(
                              //         state.countries.length, (_) {
                              //       return TextWidget(
                              //         state.countries[_].name ?? "",
                              //         style: context.bodyLarge.colorExt(
                              //             ColorManager.primary),
                              //       );
                              //     }),
                              //   );
                              // },
                              subtitle: StringManager.countryy,
                            );
                          },
                        ),

                        /*BlocBuilder<CountriesBloc, CountriesState>(
                          bloc: di<CountriesBloc>(),
                          builder: (context, state) {
                            return _RowEditInfo(
                              isFlagIcon: true,
                              title:
                                 MyDataModel.getInstance().country?.photo ?? '',
                              onTap: () {
                                state.countryEntity == null
                                    ? di<CountriesBloc>().add(
                                        SelectedCountryEvent(
                                          countryId: '',
                                          countryEntity: state.countries?[0],
                                        ),
                                      )
                                    : null;
                                Methods.showCupertinoCountriesPicker(
                                  context: context,
                                  isFirstOpen: true,
                                  onChanged: (_) {
                                    if (state.countries?[_].id != null) {
                                      CountriesScreen.countryId.value =
                                          state.countries?[_].id;
                                    }
                                    di<CountriesBloc>().add(
                                      SelectedCountryEvent(
                                        countryId: '',
                                        countryEntity: state.countries?[_],
                                      ),
                                    );
                                  },
                                  children: List.generate(
                                      state.countries?.length ?? 0, (_) {
                                    return TextWidget(
                                      state.countries?[_].name ?? "",
                                      style: context.bodyLarge.colorExt(
                                          ColorManager.testBottomColor),
                                    );
                                  }),
                                );
                              },
                              subtitle: StringManager.countryy,
                            );
                          },
                        ),
*/
                        10.hBox,
                        _RowEditInfo(
                          hasTrailing: true,
                          title: (data.bio),
                          subtitle: StringManager.status.tr(),
                          trailing: '',
                          onTap: () {
                            di<EditInformationBloc>()
                                .add(AssignInformationEvent());
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(16.0)),
                              ),
                              builder: (context) => EditInfoScreen(
                                  params: EditProfileParameter(
                                content: '${data.bio}',
                                isUsername: false,
                              )),
                            );
                            //   Navigator.pushNamed(
                            //   context,
                            //   Routes.editProfileNameOrBio,
                            //   arguments: EditProfileParameter(
                            //     content: '${data.bio}',
                            //     isUsername: false,
                            //   ),
                            // );
                          },
                        ),
                        /*60.hBox,
                        Center(
                          child: ButtonWidget(
                            isLoading: state.requestState.isLoading,
                            onPressed: () {
                              if (state.birthday.text.isNotEmpty) {
                                if (Methods.isUserUnder18(
                                  DateTime.parse(
                                    Methods().convertNumerals(
                                      state.birthday.text,
                                      toEnglish: true,
                                    ),
                                  ),
                                )) {
                                  Methods.showToast(context,
                                      message: StringManager.userUnder18.tr(),
                                      isError: true);
                                } else {
                                  di<EditInformationBloc>().add(
                                    const EditInformationEvent(),
                                  );
                                }
                              } else {
                                di<EditInformationBloc>().add(
                                  const EditInformationEvent(),
                                );
                              }
                            },
                            radius: 30.r,
                            width: 350,
                            height: 60,
                            title: StringManager.save,
                            backgroundColor: ColorManager.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        40.hBox,
                      */
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/*

 // _RowEditInfo(
                  //   widget: TextWidget(
                  //     data.bio ?? '',
                  //     style: const TextStyle(color: Colors.white),
                  //   ),
                  //   onPressed: () {
                  //     di<EditInformationBloc>().add(AssignInformationEvent());

                  //     context.pushNamedRoute(
                  //       Routes.editProfileNameOrBio,
                  //       arguments: EditProfileParameter(
                  //         content: '',
                  //         isUsername: false,
                  //       ),
                  //     );
                  //   },
                  //   text: StringManager.personalizedSignature.tr(),
                  // ),


                  BlocBuilder<EditInformationBloc, EditInformationState>(
                bloc: di<EditInformationBloc>(),
                */
/*

Form(
        key: key,
        child: Padding(
          padding: context.paddingSymmetric(horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _RowEditInfo(
                widget: PickImageBody(
                  image: data.profile?.image ?? '',
                  bloc: di<EditInformationBloc>(),
                ),
                text: StringManager.image.tr(),
              ),
               TextInputWidget(
                    // controller:,
                    StringManager.userName.tr(),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return StringManager.requiredField.tr();
                      }
                      return null;
                    },
                    onPressed: () {},
                  ),

              _RowEditInfo(
                widget: TextWidget(data.name ?? ''),
                onPressed: () {
                  context.pushNamedRoute(
                    Routes.editProfileNameOrBio,
                    arguments: EditProfileParameter(
                      content: '',
                      isUsername: true,
                    ),
                  );
                },
                text: StringManager.nickname.tr(),
              ),
              _RowEditInfo(
                widget: TextWidget(data.profile?.gender == 1
                    ? StringManager.male.tr()
                    : data.profile?.gender == 0
                        ? StringManager.female.tr()
                        : ''),
                text: StringManager.gender,
                onPressed: () {
                  Methods.showCupertinoGenderPicker(
                    context: context,
                    onChanged: (value) {
                      di<EditInformationBloc>().add(SelectedGenderEvent(
                        gender: value == 0
                            ? StringManager.male.tr()
                            : StringManager.female.tr(),
                      ));
                    },
                  );
                },
              ),
              _RowEditInfo(
                widget: TextWidget(data.profile?.birthday ?? ''),
                onPressed: () {
                  DateTime? dateTime = data.profile?.birthday == null ||
                          data.profile?.birthday == ''
                      ? DateTime.now()
                      : DateTime.parse('${data.profile?.birthday}');
                  Methods.showCupertinoDatePicker(
                    context: context,
                    initialDateTime: dateTime,
                    onDateTimeChanged: (value) {
                      di<EditInformationBloc>()
                          .add(SelectedBirthdayEvent(dateTime: value));
                    },
                  );
                },
                text: StringManager.birthday,
              ),
              BlocBuilder<CountriesBloc, CountriesState>(
                bloc: di<CountriesBloc>(),
                builder: (context, state) {
                  return _RowEditInfo(
                    widget: ImageViewWidget(
                      url: EndPoints.getImage(
                          '${MyDataModel.getInstance().country?.photo}'),
                      height: 25,
                      width: 40,
                      boxFit: BoxFit.cover,
                    ),
                    onPressed: () {
                      state.countryEntity == null
                          ? di<CountriesBloc>().add(
                              SelectedCountryEvent(
                                countryEntity: state.countries?[0],
                              ),
                            )
                          : null;
                      Methods.showCupertinoCountriesPicker(
                        context: context,
                        isFirstOpen: true,
                        onChanged: (_) {
                          if (state.countries?[_].id != null) {
                            CountriesScreen.countryId.value =
                                state.countries?[_].id;
                          }
                          di<CountriesBloc>().add(
                            SelectedCountryEvent(
                              countryEntity: state.countries?[_],
                            ),
                          );
                          Methods.printLog(
                              "select_country =====> ${state.countries?[_]}");
                        },
                        children:
                            List.generate(state.countries?.length ?? 0, (_) {
                          return TextWidget(
                            state.countries?[_].name ?? "",
                            style: context.bodyLarge,
                          );
                        }),
                      );
                      // context.pushNamedRoute(Routes.countriesScreen,
                      //     arguments: true);
                    },
                    text: StringManager.country,
                  );
                },
              ),
              _RowEditInfo(
                widget: TextWidget(data.bio ?? ''),
                onPressed: () {
                  context.pushNamedRoute(
                    Routes.editProfileNameOrBio,
                    arguments: EditProfileParameter(
                      content: '',
                      isUsername: false,
                    ),
                  );
                },
                text: StringManager.personalizedSignature.tr(),
              ),
              const Spacer(),
              BlocBuilder<EditInformationBloc, EditInformationState>(
                bloc: di<EditInformationBloc>(),
                builder: (context, state) {
                  return Center(
                    child: ButtonWidget(
                      isLoading: state.requestState.isLoading,
                      onPressed: () {
                        if (state.birthday.text.isNotEmpty) {
                          if (Methods.isUserUnder18(
                            DateTime.parse(
                              Methods().convertNumerals(
                                state.birthday.text,
                                toEnglish: true,
                              ),
                            ),
                          )) {
                            Methods.showToast(context,
                                message: StringManager.userUnder18.tr(),
                                isError: true);
                          } else {
                            di<EditInformationBloc>().add(
                              const EditInformationEvent(),
                            );
                          }
                        } else {
                          di<EditInformationBloc>().add(
                            const EditInformationEvent(),
                          );
                        }
                      },
                      radius: 20.r,
                      width: 280.w,
                      height: 50,
                      title: StringManager.save,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                },
              ),
              20.hBox,
            ],
          ),
        ),
      ),

      */
