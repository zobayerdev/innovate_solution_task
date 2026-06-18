class Airport {
  final String code;
  final String name;
  final String city;
  final String? country;

  Airport({
    required this.code,
    required this.name,
    required this.city,
    this.country,
  });

  factory Airport.fromJson(Map<String, dynamic> json, String code) {
    return Airport(
      code: code,
      name: json['airport_name'] ?? 'Unknown Airport',
      city: json['airport_city'] ?? '',
      country: json['airport_country'],
    );
  }

  String get displayName => "$name ($code)";
  String get location => city.isNotEmpty ? "$city, ${country ?? ''}" : name;
}
