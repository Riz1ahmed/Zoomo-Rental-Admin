import 'package:flutter/material.dart';
import '../rental_design.dart';

/// Shared labeled compact form input with native validation and keyboard.
class RentalFormField extends StatelessWidget {
  final String label, hint;
  final TextEditingController controller;
  final bool enabled;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  const RentalFormField(
      {super.key,
      required this.label,
      required this.hint,
      required this.controller,
      this.enabled = true,
      this.validator,
      this.keyboardType,
      this.maxLines = 1});
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: RentalDesign.ink)),
          const SizedBox(height: 3),
          TextFormField(
            controller: controller,
            enabled: enabled,
            validator: validator,
            keyboardType: keyboardType,
            minLines: 1,
            maxLines: maxLines,
            decoration: InputDecoration(
                hintText: hint,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                isDense: true,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: const BorderSide(color: RentalDesign.border)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: const BorderSide(color: RentalDesign.border))),
            style: const TextStyle(fontSize: 14, color: RentalDesign.ink),
          ),
        ],
      );
}
