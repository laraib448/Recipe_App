import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../providers/favourites_provider.dart';
import '../utils/app_theme.dart';

/// Grid-style meal card matching the two-column cards seen on the
/// Home / Categories-detail / Favourites screens, with a heart toggle.
class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;
  final String? metaLabel;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
    this.metaLabel,
  });

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<FavouritesProvider>();
    final isFav = favourites.isFavourite(meal);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: meal.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (c, u) => Container(color: AppColors.chipBg),
                    errorWidget: (c, u, e) => Container(
                      color: AppColors.chipBg,
                      child: const Icon(Icons.restaurant, color: AppColors.textGrey),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => favourites.toggleFavourite(meal),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          size: 18,
                          color: isFav ? AppColors.favouriteRed : AppColors.textGrey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (metaLabel != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 12, color: AppColors.textGrey),
                        const SizedBox(width: 4),
                        Text(metaLabel!, style: AppTextStyles.label),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal list-row style card used on the Search screen results.
class MealListTile extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;

  const MealListTile({super.key, required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<FavouritesProvider>();
    final isFav = favourites.isFavourite(meal);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: CachedNetworkImage(
                imageUrl: meal.imageUrl,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                placeholder: (c, u) => Container(width: 56, height: 56, color: AppColors.chipBg),
                errorWidget: (c, u, e) => Container(
                  width: 56,
                  height: 56,
                  color: AppColors.chipBg,
                  child: const Icon(Icons.restaurant, size: 18, color: AppColors.textGrey),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                meal.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              onPressed: () => favourites.toggleFavourite(meal),
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? AppColors.favouriteRed : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}