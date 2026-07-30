import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.public,
              size: 64,
              color: AppColors.textGrey,
            ),
            const SizedBox(height: 16),
            Text(
              'Explore Screen',
              style: AppTextStyles.subTitle,
            ),
            const SizedBox(height: 8),
            Text(
              'Coming Soon!',
              style: AppTextStyles.label,
            ),
          ],
        ),
      ),
    );
  }
}