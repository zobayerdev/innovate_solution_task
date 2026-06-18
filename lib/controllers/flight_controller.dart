import 'package:flight_system/flight_results/flight_results_screen.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../core/models/airport_model.dart';
import '../core/models/flight_model.dart';

class FlightController extends GetxController {
  var airports = <Airport>[].obs;
  var isLoadingAirports = false.obs;

  var selectedDeparture = Rx<Airport?>(null);
  var selectedArrival = Rx<Airport?>(null);

  var flightResults = <FlightItinerary>[].obs;
  var isSearching = false.obs;
  var searchError = ''.obs;

  Future<void> loadAirports() async {
    if (airports.isNotEmpty) return;

    isLoadingAirports.value = true;
    try {
      final response = await http.get(
        Uri.parse(
          'https://innotraveltech.mynetworkfiles.org/profile_picture/1320260617T182840_YCcqOAKb.json',
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        final Map<String, dynamic> airportData =
            data['data'] ?? {};

        List<Airport> airportList = [];

        airportData.forEach((code, airportInfo) {
          airportList.add(Airport.fromJson(airportInfo, code));
        });

        // Optional: Sort by city or name
        airportList.sort((a, b) => a.city.compareTo(b.city));

        airports.value = airportList;

        Get.snackbar(
          "Success",
          "${airportList.length} airports loaded",
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          "Error",
          "Failed to load airports: ${response.statusCode}",
        );
      }
    } catch (e) {
      print("Airport Load Error: $e");
      Get.snackbar("Error", "Failed to load airports. Check internet.");
    } finally {
      isLoadingAirports.value = false;
    }
  }

  Future<void> searchFlights() async {
    if (selectedDeparture.value == null || selectedArrival.value == null) {
      Get.snackbar(
        "Warning",
        "Please select both departure and arrival airports",
      );
      return;
    }

    final String from = selectedDeparture.value!.code;
    final String to = selectedArrival.value!.code;

    isSearching.value = true;
    searchError.value = '';
    flightResults.clear();

    try {
      final response = await http.get(
        Uri.parse(
          'https://innotraveltech.mynetworkfiles.org/profile_picture/1320260617T190145_iockdPHs.json',
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        List<FlightItinerary> results = [];

        // Best Flights
        if (data['best_flights'] != null) {
          for (var item in data['best_flights']) {
            try {
              results.add(FlightItinerary.fromJson(item));
            } catch (e) {
              print("Best flight parse error: $e");
            }
          }
        }

        // * Other Flights
        if (data['other_flights'] != null) {
          for (var item in data['other_flights']) {
            try {
              results.add(FlightItinerary.fromJson(item));
            } catch (e) {
              print("Other flight parse error: $e");
            }
          }
        }

        if (from != "DAC" || to != "DXB") {
          Get.snackbar(
            "Info",
            "No flights found for $from → $to\n(Only DAC-DXB demo available)",
          );
          flightResults.value = [];
        } else {
          flightResults.value = results;
        }

        if (flightResults.isNotEmpty) {
          Get.to(() => const FlightResultsScreen());
        }
      }
    } catch (e) {
      print("Search Error: $e");
      searchError.value = "Something went wrong";
      Get.snackbar("Error", "Failed to fetch flight data");
    } finally {
      isSearching.value = false;
    }
  }

  void swapAirports() {
    final temp = selectedDeparture.value;
    selectedDeparture.value = selectedArrival.value;
    selectedArrival.value = temp;
  }
}
