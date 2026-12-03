import 'package:material_ui/material_ui.dart';

import 'package:asystant_ai/src/widgets/markdown_theme_style_sheet.dart';

/// Diagram source shown the way a Markdown code block is: what a message
/// shows when its diagram cannot be drawn.
class MermaidSourceBlock extends StatelessWidget {
  const MermaidSourceBlock({super.key, required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final sheet = Theme.of(context).markdownStyleSheet;
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: sheet.codeblockDecoration,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: sheet.codeblockPadding,
        child: Text(source.trimRight(), style: sheet.code),
      ),
    );
  }
}
