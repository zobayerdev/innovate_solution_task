// class FlightSegment {
//   final String departureAirportName;
//   final String departureAirportCode;
//   final String departureTime;
//   final String arrivalAirportName;
//   final String arrivalAirportCode;
//   final String arrivalTime;
//   final int duration;
//   final String airline;
//   final String flightNumber;
//   final String? airplane;
//   final String? airlineLogo;
//   final String? travelClass;

//   FlightSegment({
//     required this.departureAirportName,
//     required this.departureAirportCode,
//     required this.departureTime,
//     required this.arrivalAirportName,
//     required this.arrivalAirportCode,
//     required this.arrivalTime,
//     required this.duration,
//     required this.airline,
//     required this.flightNumber,
//     this.airplane,
//     this.airlineLogo,
//     this.travelClass,
//   });

//   factory FlightSegment.fromJson(Map<String, dynamic> json) {
//     return FlightSegment(
//       departureAirportName: json['departure_airport']?['name'] ?? '',
//       departureAirportCode: json['departure_airport']?['id'] ?? '',
//       departureTime: json['departure_airport']?['time'] ?? '',
//       arrivalAirportName: json['arrival_airport']?['name'] ?? '',
//       arrivalAirportCode: json['arrival_airport']?['id'] ?? '',
//       arrivalTime: json['arrival_airport']?['time'] ?? '',
//       duration: json['duration']?.toInt() ?? 0,
//       airline: json['airline'] ?? 'Unknown',
//       flightNumber: json['flight_number'] ?? '',
//       airplane: json['airplane'],
//       airlineLogo: json['airline_logo'],
//       travelClass: json['travel_class'],
//     );
//   }
// }

// class FlightItinerary {
//   final List<FlightSegment> segments;
//   final List<dynamic> layovers;
//   final String totalDuration;
//   final String price;
//   final String type;
//   final String? airlineLogo;

//   FlightItinerary({
//     required this.segments,
//     required this.layovers,
//     required this.totalDuration,
//     required this.price,
//     required this.type,
//     this.airlineLogo,
//   });

//   factory FlightItinerary.fromJson(Map<String, dynamic> json) {
//     try {
//       var flightsJson = json['flights'] as List? ?? [];
//       var segments = flightsJson.map((f) => FlightSegment.fromJson(f)).toList();

//       return FlightItinerary(
//         segments: segments,
//         layovers: json['layovers'] ?? [],
//         totalDuration: json['total_duration']?.toString() ?? '0',
//         price: json['price']?.toString() ?? '0',
//         type: json['type'] ?? 'One way',
//         airlineLogo: json['airline_logo'],
//       );
//     } catch (e) {
//       print("Error parsing itinerary: $e");
//       rethrow;
//     }
//   }

//   int get stops => segments.length - 1;
// }

class FlightSegment {
  final String departureAirportName;
  final String departureAirportCode;
  final String departureTime;
  final String arrivalAirportName;
  final String arrivalAirportCode;
  final String arrivalTime;
  final int duration;
  final String airline;
  final String flightNumber;
  final String? airplane; // e.g. "Boeing 737MAX 8 Passenger"
  final String? airlineLogo;
  final String? travelClass;
  final String? legroom;
  final List<String>
  extensions; // amenities: USB, wifi, carbon estimate text etc.

  FlightSegment({
    required this.departureAirportName,
    required this.departureAirportCode,
    required this.departureTime,
    required this.arrivalAirportName,
    required this.arrivalAirportCode,
    required this.arrivalTime,
    required this.duration,
    required this.airline,
    required this.flightNumber,
    this.airplane,
    this.airlineLogo,
    this.travelClass,
    this.legroom,
    this.extensions = const [],
  });

  factory FlightSegment.fromJson(Map<String, dynamic> json) {
    return FlightSegment(
      departureAirportName: json['departure_airport']?['name'] ?? '',
      departureAirportCode: json['departure_airport']?['id'] ?? '',
      departureTime: json['departure_airport']?['time'] ?? '',
      arrivalAirportName: json['arrival_airport']?['name'] ?? '',
      arrivalAirportCode: json['arrival_airport']?['id'] ?? '',
      arrivalTime: json['arrival_airport']?['time'] ?? '',
      duration: json['duration']?.toInt() ?? 0,
      airline: json['airline'] ?? 'Unknown',
      flightNumber: json['flight_number'] ?? '',
      airplane: json['airplane'],
      airlineLogo: json['airline_logo'],
      travelClass: json['travel_class'],
      legroom: json['legroom'],
      extensions:
          (json['extensions'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
    );
  }

  /// Amenity lines only (drops the "Carbon emissions estimate: x kg" entry,
  /// since that's surfaced separately via FlightItinerary.carbonEmissionKg).
  List<String> get amenities => extensions
      .where((e) => !e.toLowerCase().startsWith('carbon emissions'))
      .toList();
}

class FlightItinerary {
  final List<FlightSegment> segments;
  final List<dynamic> layovers;
  final String totalDuration;
  final String price;
  final String type;
  final String? airlineLogo;
  final String? bookingToken;

  // Carbon emissions (from top-level "carbon_emissions" object)
  final int? carbonEmissionGrams; // this_flight, in grams
  final int? typicalEmissionGrams; // typical_for_this_route, in grams
  final int? emissionDiffPercent; // difference_percent

  FlightItinerary({
    required this.segments,
    required this.layovers,
    required this.totalDuration,
    required this.price,
    required this.type,
    this.airlineLogo,
    this.bookingToken,
    this.carbonEmissionGrams,
    this.typicalEmissionGrams,
    this.emissionDiffPercent,
  });

  factory FlightItinerary.fromJson(Map<String, dynamic> json) {
    try {
      var flightsJson = json['flights'] as List? ?? [];
      var segments = flightsJson.map((f) => FlightSegment.fromJson(f)).toList();

      final carbon = json['carbon_emissions'] as Map<String, dynamic>?;

      return FlightItinerary(
        segments: segments,
        layovers: json['layovers'] ?? [],
        totalDuration: json['total_duration']?.toString() ?? '0',
        price: json['price']?.toString() ?? '0',
        type: json['type'] ?? 'One way',
        airlineLogo: json['airline_logo'],
        bookingToken: json['booking_token'],
        carbonEmissionGrams: carbon?['this_flight']?.toInt(),
        typicalEmissionGrams: carbon?['typical_for_this_route']?.toInt(),
        emissionDiffPercent: carbon?['difference_percent']?.toInt(),
      );
    } catch (e) {
      print("Error parsing itinerary: $e");
      rethrow;
    }
  }

  int get stops => segments.length - 1;

  /// Carbon emission in kg (rounded), ready for display — e.g. "240 kg CO2".
  int? get carbonEmissionKg => carbonEmissionGrams != null
      ? (carbonEmissionGrams! / 1000).round()
      : null;

  /// Travel class taken from the first segment (itinerary-level convenience).
  String? get travelClass =>
      segments.isNotEmpty ? segments.first.travelClass : null;

  /// Amenities from the first segment, for the card's amenities column.
  List<String> get amenities =>
      segments.isNotEmpty ? segments.first.amenities : const [];

  /// "Thu, Jun 18" style label derived from the first segment's departure time
  /// (expects "yyyy-MM-dd HH:mm").
  String get departureLabel {
    if (segments.isEmpty) return '';
    final raw = segments.first.departureTime; // "2026-06-18 08:10"
    final datePart = raw.split(' ').first; // "2026-06-18"
    final parts = datePart.split('-');
    if (parts.length != 3) return raw;
    final date = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return '$weekday, $month ${date.day}';
  }
}
