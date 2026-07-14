import 'package:flutter/material.dart';
import 'package:cantine_universitaire/core/constants/app_colors.dart';

class MenuCard extends StatelessWidget {
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final double rating;
  final int ratingCount;
  final List<String> dietaryTags;
  final VoidCallback? onTap;
  final VoidCallback? onOrder;

  const MenuCard({
    super.key,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    this.rating = 0,
    this.ratingCount = 0,
    this.dietaryTags = const [],
    this.onTap,
    this.onOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.restaurant,
                                size: 40,
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.restaurant,
                            size: 40,
                            color: AppColors.primary,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 16, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              '$rating ($ratingCount)',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$price DZD',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              if (dietaryTags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: dietaryTags
                      .map((tag) => Chip(
                            label: Text(tag, style: const TextStyle(fontSize: 10)),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: AppColors.primaryContainer,
                          ))
                      .toList(),
                ),
              ],
              if (onOrder != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onOrder,
                    icon: const Icon(Icons.shopping_bag, size: 18),
                    label: const Text('Order Now'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
