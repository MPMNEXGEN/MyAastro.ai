class Astrologer {
  final String id;
  final String name;
  final String specialty;
  final String language;
  final String experience;
  final double rating;
  final int pricePerMinute;
  final String avatar;
  final List<String> tags;

  const Astrologer({
    required this.id,
    required this.name,
    required this.specialty,
    required this.language,
    required this.experience,
    required this.rating,
    required this.pricePerMinute,
    required this.avatar,
    required this.tags,
  });
}
