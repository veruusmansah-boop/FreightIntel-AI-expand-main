import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

class AppBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  final List<int> allowedIndices;

  const AppBottomNav({
    super.key,
    required this.index,
    required this.onSelect,
    this.allowedIndices = const [0, 1, 2],
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              if (allowedIndices.contains(0))
                _item(0, IconsaxPlusBold.element_3,
                    IconsaxPlusLinear.element_3, 'Dashboard'),
              if (allowedIndices.contains(1))
                _item(1, IconsaxPlusBold.truck,
                    IconsaxPlusLinear.truck, 'Operasional'),
              if (allowedIndices.contains(2))
                _item(2, IconsaxPlusBold.lamp_charge,
                    IconsaxPlusLinear.lamp_charge, 'Insight'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int i, IconData activeIcon, IconData idleIcon, String label) {
    final active = i == index;
    return Expanded(
      child: Pressable(
        semanticLabel: label,
        onTap: () {
          if (!active) HapticFeedback.selectionClick();
          onSelect(i);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: active ? 1.0 : 0.96,
              duration: const Duration(milliseconds: 220),
              curve: kEaseOut,
              child: Icon(active ? activeIcon : idleIcon,
                  size: 23, color: active ? AppColors.ink : AppColors.muted),
            ),
            const SizedBox(height: 5),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color: active ? AppColors.ink : AppColors.muted)),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: kEaseOut,
              width: active ? 16 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
          ],
        ),
      ),
    );
  }
}