import 'package:flutter/material.dart';
import '../core/models/flight_model.dart';
import '../utils/constants.dart';

class FlightCard extends StatefulWidget {
  final FlightItinerary itinerary;
  const FlightCard({super.key, required this.itinerary});

  @override
  State<FlightCard> createState() => _FlightCardState();
}

class _FlightCardState extends State<FlightCard>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() => isExpanded = !isExpanded);
    if (isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  String _formatDuration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  String _timeOnly(String dateTime) {
    // "2026-06-18 08:10" → "8:10 AM"
    final parts = dateTime.split(' ');
    if (parts.length < 2) return dateTime;
    final timeParts = parts[1].split(':');
    int hour = int.tryParse(timeParts[0]) ?? 0;
    final min = timeParts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    if (hour > 12) hour -= 12;
    if (hour == 0) hour = 12;
    return '$hour:$min $period';
  }

  String _airportCode(String name) {
    // "Hazrat Shahjalal International Airport (DAC)" → extract code if present
    final match = RegExp(r'\(([A-Z]{3})\)').firstMatch(name);
    if (match != null) return match.group(1)!;
    // fallback: last word
    return name.split(' ').last;
  }

  Color get _emissionColor {
    final diff = widget.itinerary.carbonEmissions?.differencePercent ?? 0;
    if (diff < 0) return const Color(0xFF22C55E); // green
    if (diff > 10) return const Color(0xFFEF4444); // red
    return const Color(0xFFF97316); // orange
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.itinerary.segments.first;
    final last = widget.itinerary.segments.last;
    final isNonStop = widget.itinerary.stops == 0;
    final diff = widget.itinerary.carbonEmissions?.differencePercent ?? 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Top meta row ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.04)),
            child: Row(
              children: [
                // Airline logo circle
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: widget.itinerary.airlineLogo != null
                      ? Image.network(
                          widget.itinerary.airlineLogo!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.airplanemode_active,
                            color: AppColors.primary,
                            size: 18,
                          ),
                        )
                      : const Icon(
                          Icons.airplanemode_active,
                          color: AppColors.primary,
                          size: 18,
                        ),
                ),
                const SizedBox(width: 8),
                Text(
                  first.airline,
                  style: AppTextStyle.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '· Economy',
                  style: AppTextStyle.body.copyWith(
                    color: Colors.white.withOpacity(0.45),
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                // CO₂ badge
                if (widget.itinerary.carbonEmissions != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _emissionColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.eco_rounded,
                          size: 11,
                          color: _emissionColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${widget.itinerary.carbonEmissions!.thisFlightKg} kg CO₂',
                          style: TextStyle(
                            fontSize: 11,
                            color: _emissionColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (diff != 0) ...[
                          const SizedBox(width: 3),
                          Text(
                            '${diff > 0 ? '+' : ''}$diff%',
                            style: TextStyle(
                              fontSize: 10,
                              color: _emissionColor.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // ── Main flight row ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Departure
                SizedBox(
                  width: 72,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _timeOnly(first.departureTime),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _airportCode(first.departureAirport),
                        style: AppTextStyle.body.copyWith(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Duration + arrow
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _formatDuration(widget.itinerary.totalDuration),
                        style: AppTextStyle.body.copyWith(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                      const SizedBox(height: 4),
                      _RouteArrow(stops: widget.itinerary.stops),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isNonStop
                              ? const Color(0xFF22C55E).withOpacity(0.15)
                              : const Color(0xFFF97316).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isNonStop
                              ? 'Non-stop'
                              : '${widget.itinerary.stops} stop',
                          style: TextStyle(
                            fontSize: 11,
                            color: isNonStop
                                ? const Color(0xFF22C55E)
                                : const Color(0xFFF97316),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrival
                SizedBox(
                  width: 72,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _timeOnly(last.arrivalTime),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _airportCode(last.arrivalAirport),
                        style: AppTextStyle.body.copyWith(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom action row ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 14, bottom: 12),
            child: Row(
              children: [
                // Flight number
                Text(
                  first.flightNumber,
                  style: AppTextStyle.body.copyWith(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.35),
                  ),
                ),
                if (first.aircraft != null) ...[
                  Text(
                    ' · ',
                    style: AppTextStyle.body.copyWith(
                      color: Colors.white.withOpacity(0.25),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    first.aircraft!,
                    style: AppTextStyle.body.copyWith(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.35),
                    ),
                  ),
                ],
                const Spacer(),
                // Expand toggle
                GestureDetector(
                  onTap: _toggleExpand,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.4),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Details',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 250),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.primary,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Price + Select button
                _PriceButton(price: widget.itinerary.price),
              ],
            ),
          ),

          // ── Expandable segment details ─────────────────────────────
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.25),
                border: Border(
                  top: BorderSide(color: Colors.white.withOpacity(0.07)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...widget.itinerary.segments.asMap().entries.map((e) {
                    final i = e.key;
                    final seg = e.value;
                    return Column(
                      children: [
                        _SegmentRow(
                          segment: seg,
                          timeOnly: _timeOnly,
                          airportCode: _airportCode,
                        ),
                        // Layover indicator between segments
                        if (i < widget.itinerary.segments.length - 1 &&
                            widget.itinerary.layovers != null &&
                            i < widget.itinerary.layovers!.length)
                          _LayoverRow(
                            layover: widget.itinerary.layovers![i],
                            formatDuration: _formatDuration,
                          ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Route Arrow ────────────────────────────────────────────────────────────

class _RouteArrow extends StatelessWidget {
  final int stops;
  const _RouteArrow({required this.stops});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: CustomPaint(
        painter: _RouteArrowPainter(stops: stops),
        child: const SizedBox(width: double.infinity),
      ),
    );
  }
}

class _RouteArrowPainter extends CustomPainter {
  final int stops;
  _RouteArrowPainter({required this.stops});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final y = size.height / 2;
    final arrowSize = 6.0;

    // Line
    canvas.drawLine(Offset(0, y), Offset(size.width - arrowSize, y), paint);

    // Arrowhead
    final arrowPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width - arrowSize, y - arrowSize / 2),
      Offset(size.width, y),
      arrowPaint,
    );
    canvas.drawLine(
      Offset(size.width - arrowSize, y + arrowSize / 2),
      Offset(size.width, y),
      arrowPaint,
    );

    // Stop dots
    if (stops > 0) {
      final dotPaint = Paint()
        ..color = const Color(0xFFF97316)
        ..style = PaintingStyle.fill;
      for (int i = 1; i <= stops; i++) {
        final dx = size.width * i / (stops + 1);
        canvas.drawCircle(Offset(dx, y), 3, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_RouteArrowPainter old) => old.stops != stops;
}

// ─── Price Button ────────────────────────────────────────────────────────────

class _PriceButton extends StatelessWidget {
  final int price;
  const _PriceButton({required this.price});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '\$$price',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Segment Row ─────────────────────────────────────────────────────────────

class _SegmentRow extends StatelessWidget {
  final dynamic segment;
  final String Function(String) timeOnly;
  final String Function(String) airportCode;

  const _SegmentRow({
    required this.segment,
    required this.timeOnly,
    required this.airportCode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline dot
          Column(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
              ),
              Container(
                width: 1.5,
                height: 36,
                color: AppColors.primary.withOpacity(0.3),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 1.5),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      timeOnly(segment.departureTime),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      airportCode(segment.departureAirport),
                      style: AppTextStyle.body.copyWith(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  segment.flightNumber,
                  style: AppTextStyle.body.copyWith(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.35),
                  ),
                ),
                if (segment.aircraft != null)
                  Text(
                    segment.aircraft!,
                    style: AppTextStyle.body.copyWith(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.35),
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      timeOnly(segment.arrivalTime),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      airportCode(segment.arrivalAirport),
                      style: AppTextStyle.body.copyWith(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Layover Row ─────────────────────────────────────────────────────────────

class _LayoverRow extends StatelessWidget {
  final dynamic layover;
  final String Function(int) formatDuration;

  const _LayoverRow({required this.layover, required this.formatDuration});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 20, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF97316).withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF97316).withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.access_time_rounded,
            size: 12,
            color: Color(0xFFF97316),
          ),
          const SizedBox(width: 5),
          Text(
            '${formatDuration(layover.duration)} layover · ${layover.name}',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFFF97316),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
