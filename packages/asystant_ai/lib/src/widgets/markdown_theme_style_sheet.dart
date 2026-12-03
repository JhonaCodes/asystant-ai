import 'package:material_ui/material_ui.dart';

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

/// Builds the Markdown style sheet from a `material_ui` [ThemeData].
///
/// `MarkdownStyleSheet.fromTheme` only accepts the `ThemeData` of the
/// deprecated `package:flutter/material.dart`, which is a different type.
/// This mirrors its values field by field from the current theme.
extension MarkdownThemeStyleSheet on ThemeData {
  /// The style sheet `MarkdownStyleSheet.fromTheme` would build for this theme.
  MarkdownStyleSheet get markdownStyleSheet {
    final body = textTheme.bodyMedium ?? const TextStyle(fontSize: 14);
    return MarkdownStyleSheet(
      a: const TextStyle(color: Colors.blue),
      p: body,
      pPadding: EdgeInsets.zero,
      code: body.copyWith(
        backgroundColor: cardTheme.color,
        fontFamily: 'monospace',
        fontSize: (body.fontSize ?? 14) * 0.85,
      ),
      h1: textTheme.headlineSmall,
      h1Padding: EdgeInsets.zero,
      h2: textTheme.titleLarge,
      h2Padding: EdgeInsets.zero,
      h3: textTheme.titleMedium,
      h3Padding: EdgeInsets.zero,
      h4: textTheme.bodyLarge,
      h4Padding: EdgeInsets.zero,
      h5: textTheme.bodyLarge,
      h5Padding: EdgeInsets.zero,
      h6: textTheme.bodyLarge,
      h6Padding: EdgeInsets.zero,
      em: const TextStyle(fontStyle: .italic),
      strong: const TextStyle(fontWeight: .bold),
      del: const TextStyle(decoration: .lineThrough),
      blockquote: body,
      img: body,
      checkbox: body.copyWith(color: primaryColor),
      blockSpacing: 8,
      listIndent: 24,
      listBullet: body,
      listBulletPadding: const EdgeInsets.only(right: 4),
      tableHead: const TextStyle(fontWeight: .w600),
      tableBody: body,
      tableHeadAlign: .center,
      tablePadding: const EdgeInsets.only(bottom: 4),
      tableBorder: TableBorder.all(color: dividerColor),
      tableColumnWidth: const FlexColumnWidth(),
      tableCellsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      tableCellsDecoration: const BoxDecoration(),
      blockquotePadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      blockquoteDecoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(3),
        border: Border(left: BorderSide(color: colorScheme.primary, width: 3)),
      ),
      codeblockPadding: const EdgeInsets.all(8),
      codeblockDecoration: BoxDecoration(
        color: cardTheme.color ?? cardColor,
        borderRadius: BorderRadius.circular(2),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(width: 5, color: dividerColor)),
      ),
    );
  }
}
