import 'package:flutter/material.dart';

class MeasurementsGuide extends StatefulWidget {
  const MeasurementsGuide({super.key});

  @override
  State<MeasurementsGuide> createState() => _MeasurementsGuideState();
}

class _MeasurementsGuideState extends State<MeasurementsGuide> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Measurement Guide"),
        centerTitle: true,
      ),
      body: Container(),
    );
  }
}
