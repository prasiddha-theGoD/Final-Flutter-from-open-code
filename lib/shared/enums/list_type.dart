enum SystemListType {
  watchlist,
  liked,
  watched;

  static SystemListType? fromString(String type) {
    switch (type.toLowerCase()) {
      case 'watchlist':
        return SystemListType.watchlist;
      case 'liked':
        return SystemListType.liked;
      case 'watched':
        return SystemListType.watched;
      default:
        return null;
    }
  }
}
