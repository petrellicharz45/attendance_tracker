import 'package:flutter/material.dart';
import '../../core/theme.dart';

class FInput extends StatelessWidget {
  final String? label;
  final String value;
  final ValueChanged<String> onChanged;
  final TextInputType type;
  final List<String>? options;
  final String? placeholder;
  final int? minLines;
  final int? maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;

  const FInput({
    this.label,
    required this.value,
    required this.onChanged,
    this.type = TextInputType.text,
    this.options,
    this.placeholder,
    this.minLines,
    this.maxLines,
    this.readOnly = false,
    this.onTap,
    this.suffixIcon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                label!,
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ),
          if (options != null)
            DropdownButtonFormField<String>(
              initialValue: value.isEmpty ? null : value,
              items: options!.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
              onChanged: (v) => onChanged(v ?? ''),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              ),
              style: TextStyle(fontSize: 13, color: value.isNotEmpty ? AppColors.text : AppColors.muted),
            )
          else
            TextFormField(
              // For read-only inputs (date pickers), force rebuild when value changes
              key: ValueKey(
                '${label ?? ''}|${placeholder ?? ''}|${readOnly ? value : ''}',
              ),
              keyboardType: type,
              initialValue: readOnly ? null : value,
              controller: readOnly ? TextEditingController(text: value) : null,
              onChanged: onChanged,
              minLines: minLines ?? 1,
              maxLines: maxLines ?? 1,
              readOnly: readOnly,
              onTap: onTap,
              decoration: InputDecoration(
                hintText: placeholder,
                suffixIcon: suffixIcon,
              ),
              style: TextStyle(fontSize: 13, color: AppColors.text),
            ),
        ],
      ),
    );
  }
}
