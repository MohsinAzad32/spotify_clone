import 'package:flutter/material.dart';

class CustomField extends StatelessWidget {
  final TextEditingController? controller;
  final bool obSecureText;
  final bool isReadOnly;
  final String hintText;
  final VoidCallback? onTap;
  const CustomField({
    super.key,
    this.onTap,
    required this.hintText,
    required this.controller,
    this.isReadOnly = false,
    this.obSecureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      onTap: onTap,
      readOnly: isReadOnly,
      controller: controller,
      obscureText: obSecureText,
      validator: (value) {
        if (value!.trim().isEmpty) {
          return '$hintText is empty';
        }
        return null;
      },
      decoration: InputDecoration(hintText: hintText),
    );
  }
}
