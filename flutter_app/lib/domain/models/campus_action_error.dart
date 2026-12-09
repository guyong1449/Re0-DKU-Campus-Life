class CampusActionError extends FormatException {
  const CampusActionError(this.english, String chinese) : super(chinese);

  final String english;
}
