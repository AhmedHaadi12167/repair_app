import 'package:flutter/material.dart';
import '../styles.dart';

class ServiceCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;

  const ServiceCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.iconColor = CustomerStyles.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: CustomerStyles.cardDecoration.copyWith(
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            // Handle service card tap
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: CustomerStyles.cardTitleStyle.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style:
                      CustomerStyles.cardSubtitleStyle.copyWith(fontSize: 12),
                ),
                const Spacer(),
                Row(
                  children: [
                    Text(
                      'Learn more',
                      style: TextStyle(
                        fontSize: 12,
                        color: iconColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: iconColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
