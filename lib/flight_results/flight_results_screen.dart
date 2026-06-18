import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/flight_controller.dart';
import '../../utils/constants.dart';
import '../../widgets/flight_card.dart';

class FlightResultsScreen extends StatelessWidget {
  const FlightResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FlightController>();

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        title: Text("Flight Results", style: AppTextStyle.heading),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isSearching.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.searchError.isNotEmpty) {
          return Center(
            child: Text(
              controller.searchError.value,
              style: AppTextStyle.subheading,
            ),
          );
        }

        if (controller.flightResults.isEmpty) {
          return const Center(
            child: Text(
              "No flights found",
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: controller.flightResults.length,
          itemBuilder: (context, index) {
            return FlightCard(itinerary: controller.flightResults[index]);
          },
        );
      }),
    );
  }
}
