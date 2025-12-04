import 'package:flutter/material.dart';
import 'dart:math';
import '../models/range_model.dart';

class RangeBarWidget extends StatelessWidget {
  final List<RangeModel> ranges;
  final double value;

  const RangeBarWidget({super.key, required this.ranges, required this.value});

  Color _parseColor(String hex, {Color fallback = Colors.grey}) {
    try {
      final cleaned = hex.replaceAll('#', '');
      if (cleaned.length == 6) {
        return Color(int.parse('0xff$cleaned'));
      } else if (cleaned.length == 8) {
        return Color(int.parse('0x$cleaned'));
      }
      return fallback;
    } catch (_) {
      return fallback;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ranges.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('No ranges')),
      );
    }

    final sorted = List<RangeModel>.from(ranges)
      ..sort((a, b) => a.start.compareTo(b.start));
    final minStart = sorted.first.start;
    final maxEnd = sorted
        .map((r) => r.end)
        .fold<double>(double.negativeInfinity, (prev, e) => max(prev, e));
    final total = maxEnd - minStart;

    if (!total.isFinite || total <= 0) {
      return SizedBox(
        height: 120,
        child: Center(child: Text('Invalid ranges (total=\$total)')),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 30,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;

              double safeX(double rawX, double textWidth) {
                return rawX.clamp(0, w - textWidth);
              }

              return Stack(
                children: [
                  for (final r in sorted)
                    Positioned(
                      left: safeX(((r.start - minStart) / total) * w, 30),
                      top: 0,
                      child: Text(r.start.toInt().toString()),
                    ),

                  Positioned(
                    left: safeX(((sorted.last.end - minStart) / total) * w, 30),
                    top: 0,
                    child: Text(sorted.last.end.toInt().toString()),
                  ),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: 6),

        // rounded bar
        SizedBox(
          height: 36,
          child: Row(
            children: sorted.map((r) {
              final seg = r.end - r.start;
              double widthFraction = seg / total;
              if (!widthFraction.isFinite || widthFraction <= 0) {
                widthFraction = 0.0;
              }
              final flex = max(1, (widthFraction * 1000).round());
              return Expanded(
                flex: flex,
                child: Container(
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: _parseColor(r.color),
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(r.start == sorted.first.start
                     ? 50 : 0), bottomLeft: Radius.circular(sorted.first.start == r.start ? 50 : 0), topRight: Radius.circular(r.end == sorted.last.end ? 50 : 0
                     ), bottomRight: Radius.circular(sorted.last.end == r.end ? 50 : 0)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        SizedBox(
          height: 48,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              double relative = (value - minStart) / total;
              if (!relative.isFinite) relative = 0.0;
              relative = relative.clamp(0.0, 1.0);
              final pos = relative * w;
              final triangleSize = 14.0;
              final left = (pos - triangleSize / 2).clamp(
                0.0,
                w - triangleSize,
              );
              return Stack(
                children: [
                  Positioned(
                    left: left,
                    top: 8,
                    child: CustomPaint(
                      size: Size(triangleSize, triangleSize),
                      painter: _TrianglePainter(),
                    ),
                  ),
                  Positioned(
                    left: (pos - 20).clamp(0.0, w - 40),
                    top: 26,
                    child: Text(
                      value.toInt().toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: 8),

        // legend labels below
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: sorted.map((r) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 12, height: 12, color: _parseColor(r.color)),
                const SizedBox(width: 6),
                Text('${r.start.toInt()} - ${r.end.toInt()} • ${r.label}'),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
