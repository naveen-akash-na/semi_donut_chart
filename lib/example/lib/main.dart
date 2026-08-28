import 'package:flutter/material.dart';
import 'package:semi_donut_chart/semi_donut_chart.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DemoPage(),
    ),
  );
}

class DemoPage extends StatelessWidget {
  const DemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: Center(
        child: SemiDonutChart(
          color: const Color(0xFF7B5CE1),

          percentages: const [
            35,
            15,
            20,
            12,
            13,
            5,
          ],

          names: const [
            "ABC",
            "NBC",
            "CBS",
            "CNN",
            "AOL",
            "MSN",
          ],

          width: 600,
          height: 350,
          chartHeight: 220,

          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.all(20),

          showBackground: false,
          backgroundColor: Colors.white,

          border: Border.all(
            color: Colors.grey,
            width: 0.5,
          ),

          borderRadius: 20,

          strokeWidth: 80,

          outerStartRadius: 10,
          outerEndRadius: 20,
          innerStartRadius: 20,
          innerEndRadius: 10,

          showPercentage: true,

          percentageFontSize: 14,
          percentageFontColor: Colors.white,

          fontFamily: 'Roboto',

          legendPosition: LegendPosition.left,

          animationCurve: Curves.easeInOutCubic,

          animationDuration: const Duration(
            seconds: 3,
          ),
        ),
      ),
    );
  }
}