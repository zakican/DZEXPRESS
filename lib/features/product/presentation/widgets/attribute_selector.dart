import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/product_model.dart';

class AttributeSelector extends StatelessWidget {
  final List<ProductAttributeModel> attributes;
  final Map<String, String> selectedAttributes;
  final String lang;
  final void Function(String attributeId, String valueId) onSelected;

  const AttributeSelector({
    super.key,
    required this.attributes,
    required this.selectedAttributes,
    required this.lang,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: attributes.map((attr) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _AttributeGroup(
            attribute: attr,
            selectedValueId: selectedAttributes[attr.id],
            lang: lang,
            onSelected: (valueId) => onSelected(attr.id, valueId),
          ),
        );
      }).toList(),
    );
  }
}

class _AttributeGroup extends StatelessWidget {
  final ProductAttributeModel attribute;
  final String? selectedValueId;
  final String lang;
  final ValueChanged<String> onSelected;

  const _AttributeGroup({
    required this.attribute,
    required this.selectedValueId,
    required this.lang,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isColorType = attribute.attributeType.toLowerCase() == 'color';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              attribute.localName(lang),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            if (attribute.isRequired)
              const Text(' *', style: TextStyle(color: AppTheme.errorRed)),
            if (selectedValueId != null) ...[
              const Text(': ', style: TextStyle(color: AppTheme.textSecondary)),
              Text(
                attribute.values
                    .firstWhere((v) => v.id == selectedValueId, orElse: () => attribute.values.first)
                    .localValue(lang),
                style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ],
          ],
        ),
        const Gap(8),
        isColorType
            ? _ColorSwatches(
                values: attribute.values,
                selectedId: selectedValueId,
                lang: lang,
                onSelected: onSelected,
              )
            : _ChipOptions(
                values: attribute.values,
                selectedId: selectedValueId,
                lang: lang,
                onSelected: onSelected,
              ),
      ],
    );
  }
}

class _ChipOptions extends StatelessWidget {
  final List<ProductAttributeValueModel> values;
  final String? selectedId;
  final String lang;
  final ValueChanged<String> onSelected;

  const _ChipOptions({required this.values, required this.selectedId, required this.lang, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: values.map((v) {
        final isSelected = v.id == selectedId;
        final isUnavailable = v.stockQuantity == 0;
        return GestureDetector(
          onTap: isUnavailable ? null : () => onSelected(v.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
              border: Border.all(
                color: isSelected ? AppTheme.primaryGreen : AppTheme.dividerLight,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              v.localValue(lang),
              style: TextStyle(
                color: isSelected ? Colors.white : isUnavailable ? AppTheme.textSecondary : null,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                decoration: isUnavailable ? TextDecoration.lineThrough : null,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ColorSwatches extends StatelessWidget {
  final List<ProductAttributeValueModel> values;
  final String? selectedId;
  final String lang;
  final ValueChanged<String> onSelected;

  const _ColorSwatches({required this.values, required this.selectedId, required this.lang, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: values.map((v) {
        final isSelected = v.id == selectedId;
        Color? colorValue;
        try {
          colorValue = Color(int.parse('0xFF${v.valueEn ?? v.valueAr}'));
        } catch (_) {
          colorValue = null;
        }
        return GestureDetector(
          onTap: () => onSelected(v.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: colorValue ?? AppTheme.primaryGreen.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: isSelected ? [BoxShadow(color: AppTheme.primaryGreen.withOpacity(0.4), blurRadius: 6)] : null,
            ),
            child: isSelected
                ? Icon(Icons.check_rounded, color: (colorValue?.computeLuminance() ?? 0.5) > 0.5 ? Colors.black : Colors.white, size: 18)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
