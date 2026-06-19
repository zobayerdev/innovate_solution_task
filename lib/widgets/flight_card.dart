// ignore_for_file: unnecessary_underscores, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/models/flight_model.dart';

class FlightCard extends StatefulWidget {
  final FlightItinerary itinerary;
  final VoidCallback? onSelect;

  const FlightCard({super.key, required this.itinerary, this.onSelect});

  @override
  State<FlightCard> createState() => _FlightCardState();
}

class _FlightCardState extends State<FlightCard> {
  bool _expanded = true;

  String _formatDuration(String minutesStr) {
    int minutes = int.tryParse(minutesStr) ?? 0;
    int hours = minutes ~/ 60;
    int mins = minutes % 60;
    return hours > 0 ? "${hours}h ${mins}m" : "${mins}m";
  }

  /// Converts an ISO-style "...THH:MM..." or "HH:MM" 24h string into
  /// 12-hour format with AM/PM, e.g. "19:30" -> "7:30 PM".
  String _formatTime12h(String isoDateTime) {
    final hhmm = isoDateTime.length >= 16
        ? isoDateTime.substring(11, 16)
        : isoDateTime;
    final parts = hhmm.split(':');
    if (parts.length != 2) return hhmm;
    int hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return "$hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    final itinerary = widget.itinerary;
    final firstSegment = itinerary.segments.first;
    final lastSegment = itinerary.segments.last;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ───────────────────────────────────────────
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _AirlineLogo(url: firstSegment.airlineLogo),
                  const SizedBox(width: 10),
                  Text(
                    "Departure · ${itinerary.departureLabel}",
                    style: GoogleFonts.googleSans(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (itinerary.carbonEmissionKg != null)
                    _EmissionInfo(
                      kg: itinerary.carbonEmissionKg!,
                      diffPercent: itinerary.emissionDiffPercent,
                    ),

                  // const SizedBox(width: 5),
                  // OutlinedButton(
                  //   onPressed: widget.onSelect,
                  //   style: OutlinedButton.styleFrom(
                  //     foregroundColor: const Color(0xFF8AB4F8),
                  //     side: const BorderSide(color: Color(0xFF5F6368)),
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(20),
                  //     ),
                  //     padding: const EdgeInsets.symmetric(
                  //       horizontal: 14,
                  //       vertical: 6,
                  //     ),
                  //   ),
                  //   child: Text(
                  //     "Select flight",
                  //     style: GoogleFonts.googleSans(
                  //       fontWeight: FontWeight.w600,
                  //       fontSize: 9,
                  //       color: AppColors.primary,
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(width: 10),
                  Text(
                    "\$${itinerary.price}",
                    style: GoogleFonts.googleSans(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.white70,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // *  ── Expanded detail row ──
          if (_expanded) ...[
            const Divider(height: 1, color: Color(0xFF333333)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AirlineLogo(url: firstSegment.airlineLogo, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StopRow(
                          time: _formatTime12h(firstSegment.departureTime),
                          airport:
                              "${firstSegment.departureAirportName} (${firstSegment.departureAirportCode})",
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 4,
                            top: 0,
                            bottom: 2,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 12,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: List.generate(
                                    8,
                                    (_) => const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 1,
                                      ),
                                      child: SizedBox(
                                        height: 2,
                                        width: 2,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: Colors.white38,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              Text(
                                "Travel time: ${_formatDuration(itinerary.totalDuration)}",
                                style: GoogleFonts.googleSans(
                                  color: Colors.white60,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _StopRow(
                          time: _formatTime12h(lastSegment.arrivalTime),
                          airport:
                              "${lastSegment.arrivalAirportName} (${lastSegment.arrivalAirportCode})",
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "${firstSegment.airline} · ${itinerary.travelClass ?? 'Economy'} · "
                          "${firstSegment.airplane ?? ''} · ${firstSegment.flightNumber}",
                          style: GoogleFonts.googleSans(
                            color: Colors.white38,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Amenities list
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...itinerary.amenities.map(
                          (a) => Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Text(
                              a,
                              style: GoogleFonts.googleSans(
                                color: Colors.white60,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                        if (itinerary.carbonEmissionKg != null)
                          Text(
                            "Carbon emissions estimate: ${itinerary.carbonEmissionKg} kg",
                            style: GoogleFonts.googleSans(
                              color: Colors.white60,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  final String time;
  final String airport;
  const _StopRow({required this.time, required this.airport});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Icon(Icons.circle_outlined, size: 10, color: Colors.white54),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: "$time  ·  ",
                  style: GoogleFonts.googleSans(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: airport,
                  style: GoogleFonts.googleSans(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AirlineLogo extends StatelessWidget {
  final String? url;
  final double size;
  const _AirlineLogo({this.url, this.size = 26});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(4),
      ),
      child: url != null
          ? Padding(
              padding: const EdgeInsets.all(3),
              child: Image.network(
                url!,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.flight, color: Colors.white, size: 14),
              ),
            )
          : const Icon(Icons.flight, color: Colors.white, size: 14),
    );
  }
}

class _EmissionInfo extends StatelessWidget {
  final int kg;
  final int? diffPercent;
  const _EmissionInfo({required this.kg, this.diffPercent});

  @override
  Widget build(BuildContext context) {
    final isGood = (diffPercent ?? 0) <= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "$kg kg CO₂",
          style: GoogleFonts.googleSans(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (diffPercent != null)
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color:
                  (isGood ? const Color(0xFF6FCF97) : const Color(0xFFEB5757))
                      .withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              "${diffPercent! > 0 ? '+' : ''}$diffPercent% emissions",
              style: GoogleFonts.googleSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isGood
                    ? const Color(0xFF6FCF97)
                    : const Color(0xFFEB5757),
              ),
            ),
          ),
      ],
    );
  }
}
