import 'package:flutter/material.dart';
import '../core/models/airport_model.dart';
import '../utils/constants.dart';

class AirportTile extends StatelessWidget {
  final Airport airport;
  final VoidCallback onTap;

  const AirportTile({super.key, required this.airport, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withOpacity(0.2),
        child: Text(
          airport.code,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
      title: Text(airport.name, style: AppTextStyle.subheading),
      subtitle: Text(airport.location, style: AppTextStyle.body),
      onTap: onTap,
    );
  }
}
