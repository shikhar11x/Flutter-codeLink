import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/slug_generator.dart';

class PadInputBox extends StatefulWidget {
  final Function(String) onSubmit;

  const PadInputBox({super.key, required this.onSubmit});

  @override
  State<PadInputBox> createState() => _PadInputBoxState();
}

class _PadInputBoxState extends State<PadInputBox> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _focused = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _sanitize(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]+'), '-')
        .replaceAll(RegExp(r'-{2,}'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  void _go() {
    final slug = _sanitize(_controller.text);
    widget.onSubmit(slug.isEmpty ? SlugGenerator.generate() : slug);
  }

  void _shuffle() {
    final slug = SlugGenerator.generate();
    _controller.value = TextEditingValue(
      text: slug,
      selection: TextSelection.collapsed(offset: slug.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 60,
      padding: const EdgeInsets.fromLTRB(20, 0, 7, 0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.white.withValues(alpha: _focused ? 0.28 : 0.09),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.white.withValues(alpha: _focused ? 0.06 : 0.02),
            blurRadius: 40,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          const Text(
            '/',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 16,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _go(),
              cursorColor: AppColors.white,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontFamily: 'monospace',
              ),
              decoration: const InputDecoration(
                hintText: 'your-pad-name',
                hintStyle: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 15,
                  fontFamily: 'monospace',
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          IconButton(
            onPressed: _shuffle,
            tooltip: 'Random name',
            splashRadius: 20,
            icon: const Icon(
              Icons.shuffle_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 2),
          GestureDetector(
            onTap: _go,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.whiteDim,
                borderRadius: BorderRadius.circular(13),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.white.withValues(alpha: 0.14),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.black,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}