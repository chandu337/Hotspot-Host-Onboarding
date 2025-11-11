import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class CustomTextField extends StatefulWidget {
  final String hint;
  final int maxLength;
  final ValueChanged<String> onChanged;
  final int maxLines;
  final String? initialValue;
  final int? maxWords;
  final int maxChars;

  const CustomTextField({
    super.key,
    required this.hint,
    required this.maxLength,
    required this.onChanged,
    this.maxLines = 4,
    this.initialValue,
    this.maxWords,
    this.maxChars = 600,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? "");
  }

  @override
  void didUpdateWidget(CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      _controller.text = widget.initialValue ?? "";
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    // Calculate word count
    final wordCount = _controller.text.trim().isEmpty 
        ? 0 
        : _controller.text.trim().split(RegExp(r'\s+')).length;

    return TextField(
      controller: _controller,
      style: const TextStyle(color: AppTheme.textWhite),
      maxLines: widget.maxLines,
      maxLength: widget.maxChars,
      cursorColor: AppTheme.primaryBlue,
      onChanged: (value) {
        // Enforce character limit (600 chars)
        if (value.length > widget.maxChars) {
          _controller.text = value.substring(0, widget.maxChars);
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
          return;
        }

        // Check word limit if specified
        if (widget.maxWords != null) {
          final words = value.trim().isEmpty 
              ? 0 
              : value.trim().split(RegExp(r'\s+')).length;
          
          if (words > widget.maxWords!) {
            // Truncate to max words
            final wordList = value.trim().split(RegExp(r'\s+'));
            _controller.text = wordList.take(widget.maxWords!).join(' ');
            _controller.selection = TextSelection.fromPosition(
              TextPosition(offset: _controller.text.length),
            );
            return;
          }
        }
        widget.onChanged(value);
      },
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: const TextStyle(color: AppTheme.textGrey),
        counterText: widget.maxWords != null 
            ? '$wordCount/${widget.maxWords} words'
            : '${_controller.text.length}/${widget.maxChars} characters',
        counterStyle: const TextStyle(color: AppTheme.textGrey),
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        contentPadding: EdgeInsets.symmetric(
          horizontal: width * 0.04,
          vertical: width * 0.03,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
        ),
      ),
    );
  }
}
