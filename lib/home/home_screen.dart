import 'package:flight_system/features/airport_selector/airport_selector.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/flight_controller.dart';
import '../../utils/constants.dart';
import '../flight_results/flight_results_screen.dart';

class HomeScreen extends StatelessWidget {
  final FlightController controller = Get.find();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        title: Text("Book Flights", style: AppTextStyle.heading),
        backgroundColor: AppColors.darkBg,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // From - To Section
            Card(
              color: AppColors.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Obx(
                      () => ListTile(
                        leading: const Icon(
                          Icons.flight_takeoff,
                          color: AppColors.primary,
                          size: 28,
                        ),
                        title: const Text(
                          "From",
                          style: TextStyle(color: Colors.grey),
                        ),
                        subtitle: Text(
                          controller.selectedDeparture.value?.displayName ??
                              "Select departure airport",
                          style: AppTextStyle.subheading,
                        ),
                        onTap: () => Get.to(
                          () => const AirportSelector(isDeparture: true),
                        ),
                      ),
                    ),
                    const Divider(color: Colors.grey),
                    Obx(
                      () => ListTile(
                        leading: const Icon(
                          Icons.flight_land,
                          color: AppColors.primary,
                          size: 28,
                        ),
                        title: const Text(
                          "To",
                          style: TextStyle(color: Colors.grey),
                        ),
                        subtitle: Text(
                          controller.selectedArrival.value?.displayName ??
                              "Select arrival airport",
                          style: AppTextStyle.subheading,
                        ),
                        onTap: () => Get.to(
                          () => const AirportSelector(isDeparture: false),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Search Button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () async {
                  await controller.searchFlights();
                  if (controller.flightResults.isNotEmpty) {
                    Get.to(() => const FlightResultsScreen());
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  "Search Flights",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
