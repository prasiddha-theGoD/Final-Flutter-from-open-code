enum ActivityType {
  reviewed,
  likedReview,
  commentedOnReview,
  followedUser,
  watched,
  addedToList;

  static ActivityType fromString(String type) {
    switch (type) {
      case 'REVIEWED':
        return ActivityType.reviewed;
      case 'LIKED_REVIEW':
        return ActivityType.likedReview;
      case 'COMMENTED_ON_REVIEW':
        return ActivityType.commentedOnReview;
      case 'FOLLOWED_USER':
        return ActivityType.followedUser;
      case 'WATCHED':
        return ActivityType.watched;
      case 'ADDED_TO_LIST':
        return ActivityType.addedToList;
      default:
        return ActivityType.reviewed;
    }
  }
}
