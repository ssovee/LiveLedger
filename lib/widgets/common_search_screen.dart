import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'app_fields.dart';

class CommonSearchScreen extends StatelessWidget {
  CommonSearchScreen({
    required this.controller,
    required this.hintText,
    required this.onBack,
    required this.onChanged,
    required this.results,
    this.autofocus = true,
    this.textInputAction = TextInputAction.search,
    this.categories = const [],
    this.selectedCategory,
    this.onCategorySelected,
    super.key,
  }) : assert(categories.isEmpty || selectedCategory != null),
       assert(categories.isEmpty || onCategorySelected != null);

  final TextEditingController controller;
  final String hintText;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final Widget results;
  final bool autofocus;
  final TextInputAction textInputAction;
  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String>? onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final onSelectCategory = onCategorySelected;

    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: LedgerColors.surface,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 14, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: AppSearchField(
                      controller: controller,
                      autofocus: autofocus,
                      hintText: hintText,
                      textInputAction: textInputAction,
                      onChanged: onChanged,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (categories.isNotEmpty) const SizedBox(height: 12),
          if (categories.isNotEmpty)
            SizedBox(
              height: 38,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final item = categories[index];
                  final selected = item == selectedCategory;
                  return ChoiceChip(
                    label: Text(item),
                    selected: selected,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    labelStyle: TextStyle(
                      color: selected
                          ? colors.onPrimary
                          : colors.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    selectedColor: colors.primary,
                    backgroundColor: colors.surface,
                    side: BorderSide(color: colors.outlineVariant),
                    shape: const StadiumBorder(),
                    onSelected: onSelectCategory == null
                        ? null
                        : (_) => onSelectCategory(item),
                  );
                },
              ),
            ),
          if (categories.isNotEmpty) const SizedBox(height: 8),
          Expanded(child: results),
        ],
      ),
    );
  }
}
