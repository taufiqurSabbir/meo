import 'package:general/src/features/auth/data/model/user_levels_model.dart';
import 'package:general/src/features/profile/data/model/get_badges_model.dart';
import 'package:general/src/features/profile/data/model/top_support.dart';
import 'package:general/src/features/profile/data/model/user_badges_model.dart';
import 'package:general/src/features/profile/data/model/user_intro_model.dart';
import 'package:general/src/features/profile/data/model/user_room_model.dart';
import 'package:general/src/features/profile/profile.dart';
import '../../../../core/index.dart';
import '../../../auth/auth.dart';
import '../model/gold_coin_model.dart';
import '../model/levels_badges_model.dart';
import '../model/levels_model.dart';

class ProfileRepositoryImp extends ProfileBaseRepository {
  final BaseProfileRemotelyDataSource baseProfileRemotelyDataSource;

  ProfileRepositoryImp({required this.baseProfileRemotelyDataSource});

  @override
  ResultFuture<BaseResponse<MyDataModel>> getMyData() {
    return execute<BaseResponse<MyDataModel>>(
        () => baseProfileRemotelyDataSource.getMyData());
  }

  @override
  ResultFuture<BaseResponse<List<UserModel>>> getFriendsOrFollowers(
      FFFParameter fffParameter) {
    return execute<BaseResponse<List<UserModel>>>(() =>
        baseProfileRemotelyDataSource.getFriendsOrFollowers(fffParameter));
  }

  @override
  ResultFuture<BaseResponse<String>> makeFollow({String? userId}) {
    return execute<BaseResponse<String>>(
        () => baseProfileRemotelyDataSource.follow(userId: userId!));
  }

  @override
  ResultFuture<BaseResponse<String>> makeUnFollow({String? userId}) {
    return execute<BaseResponse<String>>(
        () => baseProfileRemotelyDataSource.unFollow(userId: userId!));
  }

  @override
  ResultFuture<BaseResponse<List<AllLevels>>> fetchLevels(int type) {
    return execute<BaseResponse<List<AllLevels>>>(
        () => baseProfileRemotelyDataSource.fetchLevels(type));
  }

  @override
  ResultFuture<MyStoreModel> myStore() {
    return execute<MyStoreModel>(
      () => baseProfileRemotelyDataSource.myStore(),
    );
  }

  @override
  ResultFuture<BaseResponse<List<GoldCoinsModel>>> getGoldCoinPrices() {
    return execute<BaseResponse<List<GoldCoinsModel>>>(
      () => baseProfileRemotelyDataSource.getGoldCoinPrices(),
    );
  }

  @override
  ResultFuture<BaseResponse<List<UserModel>>> getVisitors(
      {FFFParameter? page}) {
    return execute<BaseResponse<List<UserModel>>>(
      () => baseProfileRemotelyDataSource.getVisitors(page: page),
    );
  }

  @override
  ResultFuture<String> addBloc({required String userId}) {
    return execute<String>(
      () => baseProfileRemotelyDataSource.addBloc(userId: userId),
    );
  }

  @override
  ResultFuture<String> removeBloc({required String userId}) {
    return execute<String>(
      () => baseProfileRemotelyDataSource.removeBloc(userId: userId),
    );
  }

  @override
  ResultFuture<BaseResponse<List<GiftHistoryModel>>> getGiftHistory(
      {required String userId}) {
    return execute<BaseResponse<List<GiftHistoryModel>>>(
      () => baseProfileRemotelyDataSource.getGiftHistory(userId: userId),
    );
  }

  @override
  ResultFuture<BaseResponse<UserModel>> getUserData(
      {GetUserDataParameter? getUserData}) {
    return execute<BaseResponse<UserModel>>(
      () =>
          baseProfileRemotelyDataSource.getUserData(getUserData: getUserData!),
    );
  }

  @override
  ResultFuture<String> userReport({required UserReportParameter userReport}) {
    return execute<String>(
      () => baseProfileRemotelyDataSource.reportUser(userReport: userReport),
    );
  }

  @override
  ResultFuture<BaseResponse<List<ImageData>>> getUserBadge(String id) async {
    return execute<BaseResponse<List<ImageData>>>(
      () => baseProfileRemotelyDataSource.userBadges(id),
    );
  }

  @override
  ResultFuture<BaseResponse<List<GetBadgesModel>>> fetchBadges(
      {required String type}) {
    return execute<BaseResponse<List<GetBadgesModel>>>(
        () => baseProfileRemotelyDataSource.fetchBadges(type: type));
  }

  @override
  ResultFuture<BaseResponse<List<ImageData>>> getMyAllBadge({String? id}) {
    return execute<BaseResponse<List<ImageData>>>(
        () => baseProfileRemotelyDataSource.getMyAllBadge(id: id ?? ''));
  }

  @override
  ResultFuture<BaseResponse<List<BillModel>>> fetchBill(
      {required BillParam param}) {
    return execute<BaseResponse<List<BillModel>>>(
        () => baseProfileRemotelyDataSource.fetchBill(param: param));
  }

  @override
  ResultFuture<String> pickMyBadges(List<int> ids) {
    return execute<String>(
        () => baseProfileRemotelyDataSource.pickMyBadges(ids));
  }

  @override
  ResultFuture<ReplaceWithGoldModel> getReplaceWithDiamondData() {
    return execute<ReplaceWithGoldModel>(
        () => baseProfileRemotelyDataSource.getReplaceWithDiamondData());
  }

  @override
  ResultFuture<String> exchangeDiamond({required String itemId}) {
    return execute<String>(
        () => baseProfileRemotelyDataSource.exchangeDiamond(itemId: itemId));
  }

  @override
  ResultFuture<BaseResponse<TopSupportModel>> getUserSupporter(String id) {
    return execute<BaseResponse<TopSupportModel>>(
        () => baseProfileRemotelyDataSource.getUserSupporter(id));
  }

  @override
  ResultFuture<BaseResponse<BadgesModel>> levelsBadges(int type) async {
    return execute<BaseResponse<BadgesModel>>(
      () => baseProfileRemotelyDataSource.levelsBadges(type),
    );
  }



    @override
  ResultFuture<BaseResponse<List<UserIntroModel>>> getUserIntro(
      {required String userId}) {
    return execute<BaseResponse<List<UserIntroModel>>>(
      () => baseProfileRemotelyDataSource.getUserIntro(userId: userId),
    );
  }
  
  @override
  ResultFuture<BaseResponse<UserLevelsModel>> userLevels() {
    return execute<BaseResponse<UserLevelsModel>>(
      () => baseProfileRemotelyDataSource.userLevels(),
    );
  }  
  @override
  ResultFuture<BaseResponse<UserRoomsModel>> userRooms(int userId) {
    return execute<BaseResponse<UserRoomsModel>>(
      () => baseProfileRemotelyDataSource.userRooms(userId),
    );
  }

  @override
  ResultFuture<BaseResponse<UserBadgesModel>> getUserBadges(int userId) {
    return execute<BaseResponse<UserBadgesModel>>(
      () => baseProfileRemotelyDataSource.getUserBadges(userId),
    );
  }

}
