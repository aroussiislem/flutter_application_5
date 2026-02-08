import 'package:flutter/material.dart';

class SunInputField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData? icon;
  final bool isPassword;
  final TextEditingController controller;
  final Widget? labelSuffix;

  const SunInputField({
    super.key,
    required this.label,
    required this.hint,
    this.icon,
    this.isPassword = false,
    required this.controller,
    this.labelSuffix,
  });

  @override
  State<SunInputField> createState() => _SunInputFieldState();
}

class _SunInputFieldState extends State<SunInputField> {
  bool _obscure = false;

  @override
  void initState() {
    super.initState();
    _obscure = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.label, style: TextStyle(fontWeight: FontWeight.bold)),
            if (widget.labelSuffix != null) widget.labelSuffix!,
          ],
        ),
        SizedBox(height: 8),
        TextField(
          controller: widget.controller,
          obscureText: _obscure,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.icon != null ? Icon(widget.icon) : null,
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  )
                : null,
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }
}
