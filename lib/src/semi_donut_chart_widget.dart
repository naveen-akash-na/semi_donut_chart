import 'dart:math';
import 'package:flutter/material.dart';

enum LegendPosition {
  top,
  bottom,
  left,
  right,
}

class SemiDonutChart extends StatefulWidget {
  final Color color;

  final List<double> percentages;

  final List<String>? names;

  final LegendPosition legendPosition;

  final Curve animationCurve;

  final Duration animationDuration;

  // Entire widget size
  final double? width;
  final double? height;

  // Donut drawing area height
  final double chartHeight;

  // Container border
  final Border? border;
  final double borderRadius;

  // Background
  final bool showBackground;
  final Color backgroundColor;
  final ImageProvider? backgroundImage;

  // Spacing
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  // Donut thickness
  final double strokeWidth;

  // Four section corners
  final double outerStartRadius;
  final double outerEndRadius;
  final double innerStartRadius;
  final double innerEndRadius;

  // Percentage
  final bool showPercentage;
  final double percentageFontSize;
  final Color percentageFontColor;

  // Font
  final String? fontFamily;

  const SemiDonutChart({
    super.key,
    required this.color,
    required this.percentages,
    this.names,

    // Legend
    this.legendPosition = LegendPosition.top,

    // Animation
    this.animationCurve = Curves.easeInOutCubic,
    this.animationDuration = const Duration(seconds: 2),

    // Entire widget size
    this.width = 550,
    this.height,

    // Chart
    this.chartHeight = 220,

    // Border
    this.border,
    this.borderRadius = 0,

    // Background
    this.showBackground = true,
    this.backgroundColor = Colors.white,
    this.backgroundImage,

    // Spacing
    this.padding = const EdgeInsets.all(20),
    this.margin = EdgeInsets.zero,

    // Donut
    this.strokeWidth = 80,

    // Four corners
    this.outerStartRadius = 0,
    this.outerEndRadius = 0,
    this.innerStartRadius = 0,
    this.innerEndRadius = 0,

    // Percentage
    this.showPercentage = true,
    this.percentageFontSize = 14,
    this.percentageFontColor = Colors.white,

    // Font
    this.fontFamily,
  });

  @override
  State<SemiDonutChart> createState() => _SemiDonutChartState();
}

class _SemiDonutChartState extends State<SemiDonutChart>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  late Animation<double> animation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    animation = CurvedAnimation(
      parent: controller,
      curve: widget.animationCurve,
    );

    controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final chart = SizedBox(
      height: widget.chartHeight,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return CustomPaint(
            painter: SemiDonutPainter(
              progress: animation.value,

              color: widget.color,

              percentages: widget.percentages,

              strokeWidth: widget.strokeWidth,

              // Four corners
              outerStartRadius: widget.outerStartRadius,
              outerEndRadius: widget.outerEndRadius,
              innerStartRadius: widget.innerStartRadius,
              innerEndRadius: widget.innerEndRadius,

              // Percentage
              showPercentage: widget.showPercentage,
              percentageFontSize: widget.percentageFontSize,
              percentageFontColor: widget.percentageFontColor,

              fontFamily: widget.fontFamily,
            ),
          );
        },
      ),
    );

    final legend = _buildLegend();

    return Container(
      margin: widget.margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          widget.borderRadius,
        ),
        child: Container(
          width: widget.width,
          height: widget.height,
          padding: widget.padding,
          decoration: widget.showBackground
              ? BoxDecoration(
                  color: widget.backgroundColor,
                  borderRadius: BorderRadius.circular(
                    widget.borderRadius,
                  ),
                  border: widget.border,
                  image: widget.backgroundImage != null
                      ? DecorationImage(
                          image: widget.backgroundImage!,
                          fit: BoxFit.cover,
                        )
                      : null,
                )
              : null,
          child: _buildLayout(
            chart,
            legend,
          ),
        ),
      ),
    );
  }

  Widget? _buildLegend() {
    if (widget.names == null || widget.names!.isEmpty) {
      return null;
    }

    final itemCount = min(
      widget.names!.length,
      widget.percentages.length,
    );

    return Wrap(
      spacing: 18,
      runSpacing: 12,
      direction:
          widget.legendPosition == LegendPosition.left ||
              widget.legendPosition == LegendPosition.right
          ? Axis.vertical
          : Axis.horizontal,
      children: List.generate(
        itemCount,
        (index) {
          final sectionColor = getSectionColor(
            index,
            itemCount,
          );

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: sectionColor,
                  shape: BoxShape.circle,
                ),
              ),

              const SizedBox(
                width: 7,
              ),

              Text(
                widget.names![index],
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: widget.fontFamily,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLayout(
    Widget chart,
    Widget? legend,
  ) {
    if (legend == null) {
      return chart;
    }

    switch (widget.legendPosition) {
      case LegendPosition.top:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            legend,
            const SizedBox(height: 25),
            chart,
          ],
        );

      case LegendPosition.bottom:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            chart,
            const SizedBox(height: 25),
            legend,
          ],
        );

      case LegendPosition.left:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            legend,
            const SizedBox(width: 25),
            Expanded(
              child: chart,
            ),
          ],
        );

      case LegendPosition.right:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: chart,
            ),
            const SizedBox(width: 25),
            legend,
          ],
        );
    }
  }

  Color getSectionColor(
    int index,
    int count,
  ) {
    if (count <= 1) {
      return widget.color;
    }

    final opacity =
        1.0 -
        (index / (count - 1)) * 0.65;

    return widget.color.withValues(
	  alpha: opacity.clamp(0.15, 1.0),
	);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

class SemiDonutPainter extends CustomPainter {
  final double progress;

  final Color color;

  final List<double> percentages;

  final double strokeWidth;

  // Four corners
  final double outerStartRadius;
  final double outerEndRadius;
  final double innerStartRadius;
  final double innerEndRadius;

  // Percentage
  final bool showPercentage;
  final double percentageFontSize;
  final Color percentageFontColor;

  // Font
  final String? fontFamily;

  SemiDonutPainter({
    required this.progress,
    required this.color,
    required this.percentages,
    required this.strokeWidth,
    required this.outerStartRadius,
    required this.outerEndRadius,
    required this.innerStartRadius,
    required this.innerEndRadius,
    required this.showPercentage,
    required this.percentageFontSize,
    required this.percentageFontColor,
    required this.fontFamily,
  });

  Offset polarPoint(
    Offset center,
    double radius,
    double angle,
  ) {
    return Offset(
      center.dx + cos(angle) * radius,
      center.dy + sin(angle) * radius,
    );
  }

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    if (percentages.isEmpty) {
      return;
    }

    final total = percentages.fold<double>(
      0,
      (sum, value) => sum + value,
    );

    if (total <= 0) {
      return;
    }

    final center = Offset(
      size.width / 2,
      size.height,
    );

    final outerRadius = min(
      size.width / 2,
      size.height,
    );

    final innerRadius = max(
      0.0,
      outerRadius - strokeWidth,
    );

    double startAngle = pi;

    final animatedTotalAngle = pi * progress;

    double usedAngle = 0;

    for (int i = 0; i < percentages.length; i++) {
      final value = max(
        0.0,
        percentages[i],
      );

      final sectionAngle = pi * (value / total);

      final remainingAngle =
          animatedTotalAngle - usedAngle;

      double currentSweep = 0;

      if (remainingAngle > 0) {
        currentSweep = min(
          sectionAngle,
          remainingAngle,
        );
      }

      if (currentSweep > 0) {
        _drawSection(
          canvas: canvas,
          center: center,
          outerRadius: outerRadius,
          innerRadius: innerRadius,
          startAngle: startAngle,
          sweepAngle: currentSweep,
          color: getSectionColor(i),
        );
      }

      if (showPercentage &&
          currentSweep >= sectionAngle - 0.001 &&
          sectionAngle > 0) {
        drawPercentage(
          canvas,
          center,
          outerRadius,
          innerRadius,
          startAngle,
          sectionAngle,
          value,
        );
      }

      usedAngle += sectionAngle;

      startAngle += sectionAngle;
    }
  }

  void _drawSection({
    required Canvas canvas,
    required Offset center,
    required double outerRadius,
    required double innerRadius,
    required double startAngle,
    required double sweepAngle,
    required Color color,
  }) {
    final endAngle = startAngle + sweepAngle;

    // Maximum corner radius is half of donut thickness.
    final maxCorner = strokeWidth / 2;

    final os = outerStartRadius
        .clamp(
          0.0,
          maxCorner,
        )
        .toDouble();

    final oe = outerEndRadius
        .clamp(
          0.0,
          maxCorner,
        )
        .toDouble();

    final isr = innerStartRadius
        .clamp(
          0.0,
          maxCorner,
        )
        .toDouble();

    final ier = innerEndRadius
        .clamp(
          0.0,
          maxCorner,
        )
        .toDouble();

    // Convert corner pixels to angle.
    final osAngle = outerRadius > 0
        ? os / outerRadius
        : 0.0;

    final oeAngle = outerRadius > 0
        ? oe / outerRadius
        : 0.0;

    final isAngle = innerRadius > 0
        ? isr / innerRadius
        : 0.0;

    final ieAngle = innerRadius > 0
        ? ier / innerRadius
        : 0.0;

    // Prevent corner radius from becoming
    // too large for small percentage sections.
    final maxOuterInset =
        sweepAngle * 0.35;

    final safeOsAngle = min(
      osAngle,
      maxOuterInset,
    );

    final safeOeAngle = min(
      oeAngle,
      maxOuterInset,
    );

    final maxInnerInset =
        sweepAngle * 0.35;

    final safeIsAngle = min(
      isAngle,
      maxInnerInset,
    );

    final safeIeAngle = min(
      ieAngle,
      maxInnerInset,
    );

    final outerStart = polarPoint(
      center,
      outerRadius,
      startAngle + safeOsAngle,
    );

    final outerEndSide = polarPoint(
      center,
      outerRadius - oe,
      endAngle,
    );

    final innerEndSide = polarPoint(
      center,
      innerRadius + ier,
      endAngle,
    );

    final innerEnd = polarPoint(
      center,
      innerRadius,
      endAngle - safeIeAngle,
    );

    final innerStartSide = polarPoint(
      center,
      innerRadius + isr,
      startAngle,
    );

    final outerStartSide = polarPoint(
      center,
      outerRadius - os,
      startAngle,
    );

    final path = Path();

    // Outer start
    path.moveTo(
      outerStart.dx,
      outerStart.dy,
    );

    // Outer arc
    final outerSweep = max(
      0.0,
      sweepAngle -
          safeOsAngle -
          safeOeAngle,
    );

    path.arcTo(
      Rect.fromCircle(
        center: center,
        radius: outerRadius,
      ),
      startAngle + safeOsAngle,
      outerSweep,
      false,
    );

    // Outer end corner
    final outerEndControl = polarPoint(
      center,
      outerRadius,
      endAngle,
    );

    path.quadraticBezierTo(
      outerEndControl.dx,
      outerEndControl.dy,
      outerEndSide.dx,
      outerEndSide.dy,
    );

    // End side
    path.lineTo(
      innerEndSide.dx,
      innerEndSide.dy,
    );

    // Inner end corner
    final innerEndControl = polarPoint(
      center,
      innerRadius,
      endAngle,
    );

    path.quadraticBezierTo(
      innerEndControl.dx,
      innerEndControl.dy,
      innerEnd.dx,
      innerEnd.dy,
    );

    // Inner arc
    final innerSweep = max(
      0.0,
      sweepAngle -
          safeIeAngle -
          safeIsAngle,
    );

    path.arcTo(
      Rect.fromCircle(
        center: center,
        radius: innerRadius,
      ),
      endAngle - safeIeAngle,
      -innerSweep,
      false,
    );

    // Inner start corner
    final innerStartControl = polarPoint(
      center,
      innerRadius,
      startAngle,
    );

    path.quadraticBezierTo(
      innerStartControl.dx,
      innerStartControl.dy,
      innerStartSide.dx,
      innerStartSide.dy,
    );

    // Start side
    path.lineTo(
      outerStartSide.dx,
      outerStartSide.dy,
    );

    // Outer start corner
    final outerStartControl = polarPoint(
      center,
      outerRadius,
      startAngle,
    );

    path.quadraticBezierTo(
      outerStartControl.dx,
      outerStartControl.dy,
      outerStart.dx,
      outerStart.dy,
    );

    path.close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(
      path,
      paint,
    );
  }

  Color getSectionColor(
    int index,
  ) {
    if (percentages.length <= 1) {
      return color;
    }

    final opacity =
        1.0 -
        (index /
                (percentages.length - 1)) *
            0.65;

    return color.withValues(
	  alpha: opacity.clamp(0.15, 1.0),
	);
  }

  void drawPercentage(
    Canvas canvas,
    Offset center,
    double outerRadius,
    double innerRadius,
    double startAngle,
    double sectionAngle,
    double value,
  ) {
    final middleAngle =
        startAngle + sectionAngle / 2;

    final textRadius =
        (outerRadius + innerRadius) / 2;

    final textPosition = polarPoint(
      center,
      textRadius,
      middleAngle,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text:
            "${value.toStringAsFixed(0)}%",
        style: TextStyle(
          color: percentageFontColor,
          fontSize: percentageFontSize,
          fontWeight: FontWeight.w600,
          fontFamily: fontFamily,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    textPainter.paint(
      canvas,
      Offset(
        textPosition.dx -
            textPainter.width / 2,
        textPosition.dy -
            textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(
    covariant SemiDonutPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.percentages != percentages ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.outerStartRadius !=
            outerStartRadius ||
        oldDelegate.outerEndRadius !=
            outerEndRadius ||
        oldDelegate.innerStartRadius !=
            innerStartRadius ||
        oldDelegate.innerEndRadius !=
            innerEndRadius ||
        oldDelegate.showPercentage !=
            showPercentage ||
        oldDelegate.percentageFontSize !=
            percentageFontSize ||
        oldDelegate.percentageFontColor !=
            percentageFontColor ||
        oldDelegate.fontFamily != fontFamily;
  }
}