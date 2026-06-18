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
      name:
          json['airport_name']?.toString() ??
          json['name']?.toString() ??
          'Unknown',
      city: json['city']?.toString() ?? json['airport_city']?.toString() ?? '',
      country: json['country']?.toString(),
    );
  }

  String get displayName => "$name ($code)";
  String get location => city.isNotEmpty ? "$city, ${country ?? ''}" : name;
}
