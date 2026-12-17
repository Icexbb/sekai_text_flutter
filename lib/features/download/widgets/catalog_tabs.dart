import '../../../l10n/ui_text.dart';

import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../models.dart';

class CatalogCategoryStrip extends StatelessWidget {
  const CatalogCategoryStrip({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final StoryCategory selected;
  final ValueChanged<StoryCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(context);
    return ScrollConfiguration(
      behavior: behavior.copyWith(
        dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final category in storyDirectoryCategories)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 5),
                child: CatalogCategoryButton(
                  category: category,
                  selected: category == selected,
                  onPressed: () => onSelected(category),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CatalogCategoryButton extends StatelessWidget {
  const CatalogCategoryButton({
    super.key,
    required this.category,
    required this.selected,
    required this.onPressed,
  });

  final StoryCategory category;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final colors = Theme.of(context).colorScheme;
    final label = switch (category) {
      StoryCategory.main => UiText.catalogTabs1,
      StoryCategory.event => UiText.catalogTabs2,
      StoryCategory.special => UiText.catalogTabs3,
      StoryCategory.character => UiText.catalogFilters2,
      StoryCategory.area => UiText.catalogTabs4,
      StoryCategory.greet => UiText.catalogTabs5,
    };
    return Semantics(
      selected: selected,
      child: Tooltip(
        message: category.displayLabel,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: selected
                ? colors.onPrimary
                : colors.onSurfaceVariant,
            backgroundColor: selected ? colors.primary : Colors.transparent,
            minimumSize: const Size(48, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class ActivityGroupTabs extends StatelessWidget {
  const ActivityGroupTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final Map<int, String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final behavior = ScrollConfiguration.of(context);
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: ScrollConfiguration(
        behavior: behavior.copyWith(
          dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final group in labels.entries)
                Semantics(
                  selected: group.key == selected,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelected(group.key),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: 48,
                        minWidth: 52,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: group.key == selected
                                ? colors.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Text(
                        group.value,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: group.key == selected
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontWeight: group.key == selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
