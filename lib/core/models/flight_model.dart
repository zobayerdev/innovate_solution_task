// lib/core/models/flight_model.dart

class FlightItinerary {
  final List<FlightSegment> segments;
  final int totalDuration;
  final int price;
  final int stops;
  final String? airlineLogo;
  final CarbonEmissions? carbonEmissions;
  final List<Layover>? layovers;

  FlightItinerary({
    required this.segments,
    required this.totalDuration,
    required this.price,
    required this.stops,
    this.airlineLogo,
    this.carbonEmissions,
    this.layovers,
  });

  factory FlightItinerary.fromJson(Map<String, dynamic> json) {
    final flights = json['flights'] as List<dynamic>;
    final segments = flights.map((f) => FlightSegment.fromJson(f)).toList();

    final layoversJson = json['layovers'] as List<dynamic>?;
    final layovers = layoversJson?.map((l) => Layover.fromJson(l)).toList();

    final carbonJson = json['carbon_emissions'] as Map<String, dynamic>?;
    final carbon = carbonJson != null
        ? CarbonEmissions.fromJson(carbonJson)
        : null;

    return FlightItinerary(
      segments: segments,
      totalDuration: json['total_duration'] as int,
      price: json['price'] as int,
      stops: segments.length - 1,
      airlineLogo: json['airline_logo'] as String?,
      carbonEmissions: carbon,
      layovers: layovers,
    );
  }
}

class FlightSegment {
  final String departureAirport;
  final String departureTime;
  final String arrivalAirport;
  final String arrivalTime;
  final int duration;
  final String airline;
  final String flightNumber;
  final String? aircraft;
  final String? legroom;
  final bool overnight;

  FlightSegment({
    required this.departureAirport,
    required this.departureTime,
    required this.arrivalAirport,
    required this.arrivalTime,
    required this.duration,
    required this.airline,
    required this.flightNumber,
    this.aircraft,
    this.legroom,
    this.overnight = false,
  });

  factory FlightSegment.fromJson(Map<String, dynamic> json) {
    final dep = json['departure_airport'] as Map<String, dynamic>;
    final arr = json['arrival_airport'] as Map<String, dynamic>;

    return FlightSegment(
      departureAirport: '${dep['name']} (${dep['id']})',
      departureTime: dep['time'] as String,
      arrivalAirport: '${arr['name']} (${arr['id']})',
      arrivalTime: arr['time'] as String,
      duration: json['duration'] as int,
      airline: json['airline'] as String,
      flightNumber: json['flight_number'] as String,
      aircraft: json['airplane'] as String?,
      legroom: json['legroom'] as String?,
      overnight: json['overnight'] as bool? ?? false,
    );
  }
}

class CarbonEmissions {
  final int thisFlightGrams;
  final int typicalForRouteGrams;
  final int differencePercent;

  CarbonEmissions({
    required this.thisFlightGrams,
    required this.typicalForRouteGrams,
    required this.differencePercent,
  });

  int get thisFlightKg => (thisFlightGrams / 1000).round();

  factory CarbonEmissions.fromJson(Map<String, dynamic> json) {
    return CarbonEmissions(
      thisFlightGrams: json['this_flight'] as int,
      typicalForRouteGrams: json['typical_for_this_route'] as int,
      differencePercent: json['difference_percent'] as int,
    );
  }
}

class Layover {
  final int duration;
  final String name;
  final String id;

  Layover({required this.duration, required this.name, required this.id});

  factory Layover.fromJson(Map<String, dynamic> json) {
    return Layover(
      duration: json['duration'] as int,
      name: json['name'] as String,
      id: json['id'] as String,
    );
  }
}
