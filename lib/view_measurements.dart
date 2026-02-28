import 'package:flutter/material.dart';

class ViewMeasurements extends StatefulWidget {
  const ViewMeasurements({super.key});

  @override
  State<ViewMeasurements> createState() => _ViewMeasurementsState();
}

class _ViewMeasurementsState extends State<ViewMeasurements> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Column(children: [Text('View Measurements')]));
  }
}
