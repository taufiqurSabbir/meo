import 'package:equatable/equatable.dart';

class ReelsEntity extends Equatable {
  String? url;
  String? subFrame;
  int? likeCount;
  int? id;
  int? commentCount;
  int? sendCount;
  bool? isLiked;
  String? musicName;
  String? musicImageUrl;
  String? description;
  String? createdAt;
  String? updatedAt;
  ReelUserEntity? user;
  List<ReelCommentEntity>? reelComments;

  ReelsEntity({
    this.url,
    this.subFrame,
    this.likeCount,
    this.id,
    this.commentCount,
    this.sendCount,
    this.isLiked,
    this.musicName,
    this.musicImageUrl,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.reelComments,
  });

  ReelsEntity copyWith({
    String? url,
    String? subFrame,
    int? likeCount,
    int? id,
    int? commentCount,
    int? sendCount,
    bool? isLiked,
    String? musicName,
    String? musicImageUrl,
    String? description,
    String? createdAt,
    String? updatedAt,
    ReelUserEntity? user,
    List<ReelCommentEntity>? reelComments,
  }) {
    return ReelsEntity(
      url: url ?? this.url,
      subFrame: subFrame ?? this.subFrame,
      likeCount: likeCount ?? this.likeCount,
      id: id ?? this.id,
      commentCount: commentCount ?? this.commentCount,
      sendCount: sendCount ?? this.sendCount,
      isLiked: isLiked ?? this.isLiked,
      musicName: musicName ?? this.musicName,
      musicImageUrl: musicImageUrl ?? this.musicImageUrl,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
      reelComments: reelComments ?? this.reelComments,
    );
  }

  // ReelsModel convertToReelsModel(ReelsAppModel data){
  //
  //  return ReelsModel(
  //
  //    id: data.id,
  //    isLiked: data.isLiked,
  //    commentCount: data.commentCount,
  //
  //
  //  );
  //  //method that convert from reelappmodel to reelsmodel
  // }

  @override
  List<Object?> get props => [
        url,
        subFrame,
        likeCount,
        id,
        commentCount,
        sendCount,
        musicName,
        musicImageUrl,
        description,
        createdAt,
        updatedAt,
        user,
        reelComments,
      ];
}

class ReelUserEntity extends Equatable {
  String? uuid;
  int? id;
  String? userName;
  String? profileUrl;
  String? createdAt;
  String? updatedAt;
  bool? isFollow;

  ReelUserEntity({
    this.uuid,
    this.id,
    this.userName,
    this.profileUrl,
    this.createdAt,
    this.updatedAt,
    this.isFollow,
  });

  ReelUserEntity copyWith({
    String? uuid,
    int? id,
    String? userName,
    String? profileUrl,
    String? createdAt,
    String? updatedAt,
    bool? isFollow,
  }) {
    return ReelUserEntity(
      uuid: uuid ?? this.uuid,
      id: id ?? this.id,
      userName: userName ?? this.userName,
      profileUrl: profileUrl ?? this.profileUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFollow: isFollow ?? this.isFollow,
    );
  }

  @override
  List<Object?> get props => [
        uuid,
        id,
        userName,
        profileUrl,
        createdAt,
        updatedAt,
        isFollow,
      ];
}

class ReelCommentEntity extends Equatable {
  String? comment;
  String? createdAt;
  String? updatedAt;
  ReelUserEntity? user;

  ReelCommentEntity({
    this.comment,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  ReelCommentEntity copyWith({
    String? comment,
    String? createdAt,
    String? updatedAt,
    ReelUserEntity? user,
  }) {
    return ReelCommentEntity(
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [
        comment,
        createdAt,
        updatedAt,
        user,
      ];
}

// class ReelsModel extends Equatable {
//    int? id;
//    int? userId;
//    int? senderLevel;
//    int? vipLevel;
//    String? description;
//    String? url;
//    int? shareNum;
//    int? commentNum;
//    int? likeNum;
//    bool? isLiked;
//    String? userName;
//    String? userImage;
//    bool? isFollow;
//    String? subVideo;
//    String? img;
//    int? userType;
//
//   const ReelsModel({
//     this.id,
//     this.userId,
//     this.senderLevel,
//     this.vipLevel,
//     this.description,
//     this.url,
//     this.shareNum,
//     this.commentNum,
//     this.likeNum,
//     this.isLiked,
//     this.userName,
//     this.userImage,
//     this.isFollow,
//     this.subVideo,
//     this.img,
//     this.userType,
//   });
//
//   ReelsModel copyWith({
//     int? id,
//     int? userId,
//     int? senderLevel,
//     int? vipLevel,
//     String? description,
//     String? url,
//     int? shareNum,
//     int? commentNum,
//     int? likeNum,
//     bool? isLiked,
//     String? userName,
//     String? userImage,
//     bool? isFollow,
//     String? subVideo,
//     String? img,
//     int? userType,
//   }) {
//     return ReelsModel(
//       id: id ?? this.id,
//       userId: userId ?? this.userId,
//       senderLevel: senderLevel ?? this.senderLevel,
//       vipLevel: vipLevel ?? this.vipLevel,
//       description: description ?? this.description,
//       url: url ?? this.url,
//       shareNum: shareNum ?? this.shareNum,
//       commentNum: commentNum ?? this.commentNum,
//       likeNum: likeNum ?? this.likeNum,
//       isLiked: isLiked ?? this.isLiked,
//       userName: userName ?? this.userName,
//       userImage: userImage ?? this.userImage,
//       isFollow: isFollow ?? this.isFollow,
//       subVideo: subVideo ?? this.subVideo,
//       img: img ?? this.img,
//       userType: userType ?? this.userType,
//     );
//   }
//
//   @override
//   List<Object?> get props =>
//       [
//         id,
//         userId,
//         senderLevel,
//         vipLevel,
//         description,
//         url,
//         shareNum,
//         commentNum,
//         likeNum,
//         isLiked,
//         userName,
//         userImage,
//         isFollow,
//         subVideo,
//         img,
//         userType,
//       ];
// }
