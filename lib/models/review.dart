class Review {
  final String id;
  final String authorName;
  final String authorAvatar;
  final double rating;
  final String text;
  final DateTime date;

  const Review({
    required this.id,
    required this.authorName,
    required this.authorAvatar,
    required this.rating,
    required this.text,
    required this.date,
  });
}
