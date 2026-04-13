import 'package:flutter/material.dart';
import 'package:afri_commerce/constants.dart';

class SkeletonCircle extends StatelessWidget {
  final double size;
  final double? radius;

  const SkeletonCircle({
    super.key,
    this.size = 40,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: _buildShimmerEffect(context),
    );
  }

  Widget _buildShimmerEffect(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (isDark ? Colors.white24 : Colors.black12),
            (isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.05)),
            (isDark ? Colors.white24 : Colors.black12),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(bounds);
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ),
    );
  }
}

class SkeletonRectangle extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonRectangle({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: _buildShimmerEffect(context),
    );
  }

  Widget _buildShimmerEffect(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (isDark ? Colors.white24 : Colors.black12),
            (isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.05)),
            (isDark ? Colors.white24 : Colors.black12),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(bounds);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ),
    );
  }
}

class SkeletonCard extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const SkeletonCard({
    super.key,
    this.width,
    this.height = 120,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: _buildShimmerEffect(context),
    );
  }

  Widget _buildShimmerEffect(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (isDark ? Colors.white24 : Colors.black12),
            (isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.05)),
            (isDark ? Colors.white24 : Colors.black12),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(bounds);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ),
    );
  }
}

class SkeletonListTile extends StatelessWidget {
  final double? width;

  const SkeletonListTile({super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: defaultPadding / 2,
      ),
      child: Row(
        children: [
          const SkeletonCircle(size: 50),
          const SizedBox(width: defaultPadding),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonRectangle(
                  width: width ?? 200,
                  height: 16,
                  borderRadius: 4,
                ),
                const SizedBox(height: 8),
                SkeletonRectangle(
                  width: (width ?? 200) * 0.75,
                  height: 12,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SkeletonLoading extends StatelessWidget {
  final int itemCount;
  final SkeletonType type;

  const SkeletonLoading({
    super.key,
    this.itemCount = 5,
    this.type = SkeletonType.listTile,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        switch (type) {
          case SkeletonType.listTile:
            return const SkeletonListTile();
          case SkeletonType.card:
            return Padding(
              padding: const EdgeInsets.all(defaultPadding / 2),
              child: SkeletonCard(
                width: double.infinity,
                height: 150,
              ),
            );
          case SkeletonType.custom:
            return const SizedBox.shrink();
        }
      },
    );
  }
}

enum SkeletonType { listTile, card, custom }
