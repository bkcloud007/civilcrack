import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

class LatexText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  const LatexText({
    Key? key,
    required this.text,
    this.style,
    this.textAlign,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Parse text for LaTeX (between $ signs)
    final parts = _parseLatex(text);

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: parts.map((part) {
        if (part.isLatex) {
          return Math.tex(
            part.content,
            textStyle: style,
            mathStyle: MathStyle.text,
          );
        } else {
          return Text(
            part.content,
            style: style,
            textAlign: textAlign,
          );
        }
      }).toList(),
    );
  }

  List<_TextPart> _parseLatex(String input) {
    final parts = <_TextPart>[];
    final regex = RegExp(r'\$(.*?)\$');
    int lastIndex = 0;

    for (final match in regex.allMatches(input)) {
      // Add text before LaTeX
      if (match.start > lastIndex) {
        parts.add(_TextPart(
          content: input.substring(lastIndex, match.start),
          isLatex: false,
        ));
      }

      // Add LaTeX content
      parts.add(_TextPart(
        content: match.group(1)!,
        isLatex: true,
      ));

      lastIndex = match.end;
    }

    // Add remaining text
    if (lastIndex < input.length) {
      parts.add(_TextPart(
        content: input.substring(lastIndex),
        isLatex: false,
      ));
    }

    return parts;
  }
}

class _TextPart {
  final String content;
  final bool isLatex;

  _TextPart({required this.content, required this.isLatex});
}

// Example usage:
// LatexText(text: 'The formula is $E = mc^2$ where E is energy')
