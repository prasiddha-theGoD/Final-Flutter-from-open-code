enum MovieSource {
  tmdb('TMDB'),
  nepali('NEPALI');

  final String displayName;
  const MovieSource(this.displayName);

  static MovieSource fromString(String source) {
    switch (source.toUpperCase()) {
      case 'NEPALI':
        return MovieSource.nepali;
      default:
        return MovieSource.tmdb;
    }
  }
}
