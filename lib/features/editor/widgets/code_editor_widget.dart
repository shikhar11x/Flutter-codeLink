import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import 'remote_cursors_layer.dart';

class CodeEditorWidget extends StatefulWidget {
  final CodeController controller;
  final bool readOnly;
  final Function(String)? onChanged;
  final int fontSize;
  final bool showLineNumbers;
  final bool wordWrap;
  final ValueListenable<List<RemoteCursor>>? remoteCursors;

  const CodeEditorWidget({
    super.key,
    required this.controller,
    this.readOnly = false,
    this.onChanged,
    this.fontSize = 14,
    this.showLineNumbers = true,
    this.wordWrap = false,
    this.remoteCursors,
  });

  @override
  State<CodeEditorWidget> createState() => _CodeEditorWidgetState();
}

class _CodeEditorWidgetState extends State<CodeEditorWidget> {
  final GlobalKey _fieldKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final fs = w.fontSize.toDouble();

    return CodeTheme(
      data: CodeThemeData(styles: atomOneDarkTheme),
      child: SingleChildScrollView(
        // Floating Run / dock ke peeche last lines na chhupein
        padding: const EdgeInsets.only(bottom: 112),
        child: Stack(
          children: [
            CodeField(
              key: _fieldKey,
              controller: w.controller,
              readOnly: w.readOnly,
              onChanged: w.onChanged,
              wrap: w.wordWrap,
              cursorColor: AppColors.white,
              textStyle: GoogleFonts.jetBrainsMono(
                fontSize: fs,
                height: EditorMetrics.lineHeightFactor,
              ),
              gutterStyle: GutterStyle(
                width: w.showLineNumbers ? 48 : 0,
                margin: w.showLineNumbers ? 8 : 0,
                showLineNumbers: w.showLineNumbers,
                textStyle: GoogleFonts.jetBrainsMono(
                  color: AppColors.textMuted,
                  fontSize: fs,
                  height: EditorMetrics.lineHeightFactor,
                ),
                background: AppColors.surface,
                textAlign: TextAlign.center,
              ),
              background: AppColors.bg,
              minLines: 30,
            ),

            if (w.showLineNumbers)
              Positioned(
                top: 0,
                bottom: 0,
                left: 42,
                child: Container(
                  width: 1,
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),

            if (w.remoteCursors != null)
              Positioned.fill(
                child: RemoteCursorsLayer(
                  cursors: w.remoteCursors!,
                  controller: w.controller,
                  fieldKey: _fieldKey,
                  fontSize: fs,
                  hasGutter: w.showLineNumbers,
                  wrap: w.wordWrap,
                ),
              ),
          ],
        ),
      ),
    );
  }
}