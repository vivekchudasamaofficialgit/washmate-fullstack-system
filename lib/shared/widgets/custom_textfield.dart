import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final bool isPassword;
  final String? Function(String?) validator;

  final TextInputType keyboardType;
  final TextInputAction textInputAction;

  final String? hintText;
  final IconData? prefixIcon;

  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;

  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.hintText,
    this.prefixIcon,
    this.focusNode,
    this.nextFocusNode,
    this.enabled = true,
    this.inputFormatters,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool obscure;

  @override
  void initState() {
    super.initState();
    obscure = widget.isPassword;
  }

  void _handleSubmit(BuildContext context) {
    if (widget.textInputAction == TextInputAction.next &&
        widget.nextFocusNode != null) {
      FocusScope.of(context).requestFocus(widget.nextFocusNode);
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: widget.isPassword ? obscure : false,
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      enabled: widget.enabled,
      inputFormatters: widget.inputFormatters,
      onFieldSubmitted: (_) => _handleSubmit(context),

      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hintText,
        prefixIcon:
        widget.prefixIcon != null ? Icon(widget.prefixIcon) : null,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 1.5,
          ),
        ),

        suffixIcon: widget.isPassword
            ? IconButton(
          icon: Icon(
            obscure
                ? Icons.visibility
                : Icons.visibility_off,
          ),
          onPressed: () {
            setState(() => obscure = !obscure);
          },
        )
            : null,
      ),
    );
  }
}