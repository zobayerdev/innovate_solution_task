// ignore_for_file: unnecessary_underscores, deprecated_member_use

import 'package:flutter/material.dart';
import '../core/models/flight_model.dart';
import '../utils/constants.dart';
import 'package:google_fonts/google_fonts.dart';

class FlightCard extends StatelessWidget {
  final FlightItinerary itinerary;

  const FlightCard({super.key, required this.itinerary});

  String _formatDuration(String minutesStr) {
    int minutes = int.tryParse(minutesStr) ?? 0;
    int hours = minutes ~/ 60;
    int mins = minutes % 60;
    return hours > 0 ? "${hours}h ${mins}m" : "${mins}m";
  }

  @override
  Widget build(BuildContext context) {
    final firstSegment = itinerary.segments.first;
    final lastSegment = itinerary.segments.last;
    final isNonStop = itinerary.stops == 0;

    return Card(
      color: AppColors.cardBg,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Airline Logo + Name + Price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Airline Info
                Row(
                  children: [
                    if (firstSegment.airlineLogo != null)
                      Image.network(
                        firstSegment.airlineLogo!,
                        height: 28,
                        width: 28,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.airplanemode_active,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          firstSegment.airline,
                          style: AppTextStyle.subheading.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          firstSegment.flightNumber,
                          style: AppTextStyle.body.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),

                // Price
                Text(
                  "\$${itinerary.price}",
                  style: GoogleFonts.roboto(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Time & Route
            Row(
              children: [
                // Departure
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        firstSegment.departureTime.substring(11, 16), // HH:MM
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        firstSegment.departureAirportCode,
                        style: AppTextStyle.body,
                      ),
                    ],
                  ),
                ),

                // Arrow + Duration
                Column(
                  children: [
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDuration(itinerary.totalDuration),
                      style: AppTextStyle.body.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                // Arrival
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        lastSegment.arrivalTime.substring(11, 16), // HH:MM
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        lastSegment.arrivalAirportCode,
                        style: AppTextStyle.body,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Stops Info
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isNonStop
                        ? Colors.green.withOpacity(0.25)
                        : Colors.orange.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isNonStop
                        ? "Non-stop"
                        : "${itinerary.stops} stop${itinerary.stops > 1 ? 's' : ''}",
                    style: TextStyle(
                      color: isNonStop ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                if (!isNonStop && itinerary.layovers.isNotEmpty)
                  Expanded(
                    child: Text(
                      "Layover: ${itinerary.layovers.first['name'] ?? ''}",
                      style: AppTextStyle.body.copyWith(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),

            // Multiple Segments Info
            if (itinerary.segments.length > 1) ...[
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "${itinerary.segments.length} segments • Tap for details",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
