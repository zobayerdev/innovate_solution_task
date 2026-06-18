import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/flight_controller.dart';
import '../../core/models/airport_model.dart';
import '../../widgets/airport_tile.dart'; // ← এটা খুব জরুরি
import '../../utils/constants.dart';

class AirportSelector extends StatefulWidget {
  final bool isDeparture;

  const AirportSelector({super.key, required this.isDeparture});

  @override
  State<AirportSelector> createState() => _AirportSelectorState();
}

class _AirportSelectorState extends State<AirportSelector> {
  final FlightController controller = Get.find();
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    controller.loadAirports();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        title: Text(
          widget.isDeparture ? "Select Departure" : "Select Arrival",
          style: AppTextStyle.heading,
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search airport or code...",
                hintStyle: AppTextStyle.body,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: AppColors.cardBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() => searchQuery = value.toLowerCase());
              },
            ),
          ),

          // Airport List
          Expanded(
            child: Obx(() {
              if (controller.isLoadingAirports.value) {
                return const Center(child: CircularProgressIndicator());
              }

              List<Airport> filteredAirports = controller.airports.where((
                airport,
              ) {
                return airport.name.toLowerCase().contains(searchQuery) ||
                    airport.code.toLowerCase().contains(searchQuery) ||
                    airport.city.toLowerCase().contains(searchQuery);
              }).toList();

              if (filteredAirports.isEmpty) {
                return const Center(
                  child: Text(
                    "No airport found",
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                itemCount: filteredAirports.length,
                itemBuilder: (context, index) {
                  final airport = filteredAirports[index];
                  return AirportTile(
                    airport: airport,
                    onTap: () {
                      if (widget.isDeparture) {
                        controller.selectedDeparture.value = airport;
                      } else {
                        controller.selectedArrival.value = airport;
                      }
                      Get.back();
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
