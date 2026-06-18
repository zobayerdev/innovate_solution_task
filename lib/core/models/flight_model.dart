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
  final String? airplane;
  final String? airlineLogo;
  final String? travelClass;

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
    );
  }
}

class FlightItinerary {
  final List<FlightSegment> segments;
  final List<dynamic> layovers;
  final String totalDuration;
  final String price;
  final String type;
  final String? airlineLogo;

  FlightItinerary({
    required this.segments,
    required this.layovers,
    required this.totalDuration,
    required this.price,
    required this.type,
    this.airlineLogo,
  });

  factory FlightItinerary.fromJson(Map<String, dynamic> json) {
    try {
      var flightsJson = json['flights'] as List? ?? [];
      var segments = flightsJson.map((f) => FlightSegment.fromJson(f)).toList();

      return FlightItinerary(
        segments: segments,
        layovers: json['layovers'] ?? [],
        totalDuration: json['total_duration']?.toString() ?? '0',
        price: json['price']?.toString() ?? '0',
        type: json['type'] ?? 'One way',
        airlineLogo: json['airline_logo'],
      );
    } catch (e) {
      print("Error parsing itinerary: $e");
      rethrow;
    }
  }

  int get stops => segments.length - 1;
}
