import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../core/models/airport_model.dart';
import '../core/models/flight_model.dart';

class FlightController extends GetxController {
  // Observable variables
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

      print("Response Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> fullData = json.decode(response.body);

        // এখানে 'data' কী থেকে এয়ারপোর্ট নিতে হবে
        final Map<String, dynamic> airportMap = fullData['data'] ?? {};

        print("Total Airports in JSON: ${airportMap.length}");

        List<Airport> airportList = [];

        airportMap.forEach((code, airportData) {
          try {
            airportList.add(Airport.fromJson(airportData, code));
          } catch (e) {
            print("Error parsing $code: $e");
          }
        });

        airports.value = airportList;
        print("✅ Successfully loaded ${airportList.length} airports");

        Get.snackbar(
          "Success",
          "${airportList.length} airports loaded",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print("Exception: $e");
      Get.snackbar("Error", "Failed to load airports: $e");
    } finally {
      isLoadingAirports.value = false;
    }
  }

  // Flight Search
  Future<void> searchFlights() async {
    if (selectedDeparture.value == null || selectedArrival.value == null) {
      Get.snackbar("Warning", "Please select departure and arrival airports");
      return;
    }

    isSearching.value = true;
    searchError.value = '';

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
          results.addAll(
            (data['best_flights'] as List)
                .map((e) => FlightItinerary.fromJson(e))
                .toList(),
          );
        }

        // Other Flights
        if (data['other_flights'] != null) {
          results.addAll(
            (data['other_flights'] as List)
                .map((e) => FlightItinerary.fromJson(e))
                .toList(),
          );
        }

        flightResults.value = results;
      }
    } catch (e) {
      searchError.value = "Failed to fetch flights";
      Get.snackbar("Error", "Something went wrong");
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
