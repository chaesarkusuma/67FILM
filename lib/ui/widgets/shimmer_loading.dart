import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/reelplay_theme.dart';

class HomeShimmerLoading extends StatelessWidget {
  const HomeShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ReelPlayTheme.surface,
      highlightColor: ReelPlayTheme.surfaceHighlight,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 410,
              width: double.infinity,
              color: ReelPlayTheme.surfaceElevated,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(
                  4,
                  (_) => Container(
                    margin: const EdgeInsets.only(right: 10),
                    width: 78,
                    height: 36,
                    decoration: BoxDecoration(
                      color: ReelPlayTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: ReelPlayTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 130,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: ReelPlayTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
