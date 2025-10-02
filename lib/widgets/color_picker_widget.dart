import 'package:flutter/material.dart';
import '../models/color_theme.dart';
import 'reusable_text.dart';

class ColorPickerWidget extends StatelessWidget {
  final ColorTheme selectedTheme;
  final Function(ColorTheme) onThemeSelected;

  const ColorPickerWidget({
    super.key,
    required this.selectedTheme,
    required this.onThemeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReusableText.bodyMedium(
          'Card Color Theme',
          fontWeight: FontWeight.w600,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            children: [
              // Preview of selected theme
              _buildThemePreview(selectedTheme),
              const SizedBox(height: 16),
              // Color theme grid
              _buildColorThemeGrid(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildThemePreview(ColorTheme theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: theme.wishButtonColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              ReusableText.bodySmall(
                'Preview',
                color: theme.textColor,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ReusableText.bodySmall(
            'Sample Title',
            color: theme.textColor,
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 4),
          ReusableText.caption(
            'Sample Date',
            color: theme.textColor.withOpacity(0.7),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: theme.wishButtonColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: ReusableText.caption(
              'Send Wish',
              color: theme.wishButtonTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorThemeGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3.5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: ColorTheme.predefinedThemes.length,
      itemBuilder: (context, index) {
        final theme = ColorTheme.predefinedThemes[index];
        final isSelected = theme.type == selectedTheme.type;
        
        return GestureDetector(
          onTap: () => onThemeSelected(theme),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? theme.wishButtonColor : Colors.grey[300]!,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Color indicators
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey[400]!, width: 1),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: theme.wishButtonColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                // Theme name
                Expanded(
                  child: ReusableText.caption(
                    theme.name,
                    color: theme.textColor,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                // Selection indicator
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: theme.wishButtonColor,
                    size: 16,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
