import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';
import '../core/utils/formatters.dart';
import '../models/game_detail.dart';

/// Amber block: lowest price this game ever had, and today's best vs. that.
class CheapestEverCard extends StatelessWidget {
  const CheapestEverCard({super.key, required this.detail});

  final GameDetail detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onColor = scheme.onPrimaryContainer;
    final date = detail.cheapestPriceDate;
    final best = detail.bestDeal?.price;
    final record = detail.cheapestPriceEver;

    final String comparison;
    if (best == null) {
      comparison = 'No store sells it right now';
    } else if (best <= record + 0.005) {
      comparison = 'Today’s best matches the record';
    } else {
      comparison = 'Today’s best is ${formatMoney(best - record)} above the record';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
            child: Icon(Icons.local_fire_department_outlined, color: scheme.onPrimary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cheapest ever',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: onColor),
                ),
                Text(
                  date == null ? formatPrice(record) : '${formatPrice(record)} on ${formatDate(date)}',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 17,
                    height: 22 / 17,
                    fontWeight: FontWeight.w700,
                    color: onColor,
                  ),
                ),
                Text(comparison, style: TextStyle(fontSize: 12, color: onColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
