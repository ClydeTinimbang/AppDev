import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'section_card.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.blush,
            child: Icon(Icons.person, size: 32, color: AppColors.maroon),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppState.instance.userName.toUpperCase(),
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 4),
                const Text(
                  'BS Information Technology\nLPU Cavite',
                  style: TextStyle(
                      fontSize: 16, color: AppColors.subtext, height: 1.4),
                ),
              ],
            ),
          ),
          const Icon(Icons.verified, color: AppColors.maroon, size: 36),
        ],
      ),
    );
  }
}
