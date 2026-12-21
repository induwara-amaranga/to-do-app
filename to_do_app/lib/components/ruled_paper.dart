import 'package:flutter/material.dart';

/// Measurements of one ruled-paper style. Text drawn on the paper must use
/// [textStyle] and [strut] so each line sits on a rule.
class RuledPaperSpec {
  /// Distance between two rules.
  final double lineHeight;
  final double fontSize;

  /// Blank header above the first rule (where a notebook page has its
  /// date line).
  final double headerHeight;

  /// Distance of the red margin line from the left edge.
  final double marginX;

  const RuledPaperSpec({
    required this.lineHeight,
    required this.fontSize,
    required this.headerHeight,
    required this.marginX,
  });

  /// The full-page note editor.
  static const page = RuledPaperSpec(
    lineHeight: 32,
    fontSize: 18,
    headerHeight: 48,
    marginX: 44,
  );

  /// Small previews (pinned notes on the task list).
  static const mini = RuledPaperSpec(
    lineHeight: 17,
    fontSize: 11.5,
    headerHeight: 14,
    marginX: 16,
  );

  /// Where text starts, so its lines land on the rules.
  EdgeInsets get textPadding =>
      EdgeInsets.fromLTRB(marginX + fontSize * 0.6, headerHeight, 14, 8);

  StrutStyle get strut => StrutStyle(
    fontSize: fontSize,
    height: lineHeight / fontSize,
    forceStrutHeight: true,
  );

  TextStyle textStyle(Color color) => TextStyle(
    fontSize: fontSize,
    height: lineHeight / fontSize,
    color: color,
  );
}

/// The paper's colours: warm white with blue rules and a red margin, or a
/// dimmed version in dark mode.
class RuledPaperColors {
  final Color paper;
  final Color rule;
  final Color margin;
  final Color ink;
  final Color faintInk;

  const RuledPaperColors({
    required this.paper,
    required this.rule,
    required this.margin,
    required this.ink,
    required this.faintInk,
  });

  static const light = RuledPaperColors(
    paper: Color(0xFFFFFCF2),
    rule: Color(0xFFB8D0EA),
    margin: Color(0xFFE59A9A),
    ink: Color(0xFF1F2A44),
    faintInk: Color(0xFF8A8F9C),
  );

  static const dark = RuledPaperColors(
    paper: Color(0xFF2A2822),
    rule: Color(0xFF3C4A5C),
    margin: Color(0xFF7A3E3E),
    ink: Color(0xFFE8E4D8),
    faintInk: Color(0xFF8E8A80),
  );

  static RuledPaperColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Draws the rules and the margin line over the whole area it is given, so
/// the rules continue as the text grows.
class RuledPaperPainter extends CustomPainter {
  final RuledPaperSpec spec;
  final RuledPaperColors colors;

  const RuledPaperPainter(this.spec, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final rule =
        Paint()
          ..color = colors.rule
          ..strokeWidth = 1;
    // A rule sits just under each line's baseline, like notebook paper.
    final drop = spec.lineHeight * 0.2;
    for (
      var y = spec.headerHeight + spec.lineHeight - drop;
      y < size.height;
      y += spec.lineHeight
    ) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
    final margin =
        Paint()
          ..color = colors.margin
          ..strokeWidth = spec == RuledPaperSpec.mini ? 1 : 1.5;
    canvas.drawLine(
      Offset(spec.marginX, 0),
      Offset(spec.marginX, size.height),
      margin,
    );
  }

  @override
  bool shouldRepaint(RuledPaperPainter old) =>
      old.spec != spec || old.colors != colors;
}

/// A sheet of ruled paper with [child] written on it.
class RuledPaper extends StatelessWidget {
  final RuledPaperSpec spec;
  final Widget child;

  /// Shown in the header strip, right-aligned (e.g. the note's date).
  final Widget? header;
  final double radius;

  const RuledPaper({
    super.key,
    required this.spec,
    required this.child,
    this.header,
    this.radius = 6,
  });

  @override
  Widget build(BuildContext context) {
    final colors = RuledPaperColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.paper,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          painter: RuledPaperPainter(spec, colors),
          child: Stack(
            children: [
              Padding(padding: spec.textPadding, child: child),
              if (header != null)
                Positioned(
                  top: 0,
                  right: 12,
                  height: spec.headerHeight,
                  left: spec.marginX + 8,
                  child: Align(alignment: Alignment.centerRight, child: header),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
