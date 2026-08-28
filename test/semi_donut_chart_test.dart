import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semi_donut_chart/semi_donut_chart.dart';

void main() {
  test('SemiDonutChart can be created', () {
    const chart = SemiDonutChart(
      color: Color(0xFF7B5CE1),
      percentages: [50, 50],
    );

    expect(chart.percentages.length, 2);
  });
}