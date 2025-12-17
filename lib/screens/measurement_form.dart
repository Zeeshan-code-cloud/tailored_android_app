import 'package:flutter/material.dart';

class MeasurementForm extends StatefulWidget {
  final String? size;
  final Map<String, String> defaults;
  final void Function(Map<String, num>)? onChanged;

  const MeasurementForm({
    super.key,
    required this.size,
    required this.defaults,
    this.onChanged,
  });

  @override
  State<MeasurementForm> createState() => _MeasurementFormState();
}

class _MeasurementFormState extends State<MeasurementForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController heightCtrl;
  late final TextEditingController chestCtrl;
  late final TextEditingController waistCtrl;
  late final TextEditingController hipCtrl;
  late final TextEditingController shoulderCtrl;
  late final TextEditingController sleeveCtrl;
  late final TextEditingController lengthCtrl;

  @override
  void initState() {
    super.initState();
    heightCtrl = TextEditingController();
    chestCtrl = TextEditingController();
    waistCtrl = TextEditingController();
    hipCtrl = TextEditingController();
    shoulderCtrl = TextEditingController();
    sleeveCtrl = TextEditingController();
    lengthCtrl = TextEditingController();
    _applyDefaults();
  }

  @override
  void didUpdateWidget(covariant MeasurementForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.size != oldWidget.size) {
      _applyDefaults();
    }
  }

  void _applyDefaults() {
    final def = widget.size != null ? widget.defaults[widget.size!] : null;

    // Use toString() so both int and String defaults work
    heightCtrl.text = '';
    chestCtrl.text  = '';
    waistCtrl.text  = '';
    hipCtrl.text    = '';
    shoulderCtrl.text =  '';
    sleeveCtrl.text =  '';
    lengthCtrl.text = '';

    _notifyChange();
  }


  @override
  void dispose() {
    heightCtrl.dispose();
    chestCtrl.dispose();
    waistCtrl.dispose();
    hipCtrl.dispose();
    shoulderCtrl.dispose();
    sleeveCtrl.dispose();
    lengthCtrl.dispose();
    super.dispose();
  }

  bool validate() => _formKey.currentState?.validate() ?? false;

  Map<String, num> getMeasurements() {
    return {
      'height': num.parse(heightCtrl.text.trim()),
      'chest': num.parse(chestCtrl.text.trim()),
      'waist': num.parse(waistCtrl.text.trim()),
      'hip': num.parse(hipCtrl.text.trim()),
      'shoulder': num.parse(shoulderCtrl.text.trim()),
      'sleeve': num.parse(sleeveCtrl.text.trim()),
      'length': num.parse(lengthCtrl.text.trim()),
    };
  }

  void _notifyChange() {
    if (widget.onChanged != null) {
      try {
        final m = getMeasurements();
        widget.onChanged!(m);
      } catch (_) {}
    }
  }

  Widget _numberField(TextEditingController ctrl, String label) {
    return TextFormField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Required';
        final n = num.tryParse(v.trim());
        if (n == null || n <= 0) return 'Enter a valid number';
        return null;
      },
      onChanged: (_) => _notifyChange(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.size == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Measurements for ${widget.size}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  SizedBox(width: 160, child: _numberField(heightCtrl, 'Height (cm)')),
                  SizedBox(width: 160, child: _numberField(chestCtrl, 'Chest (cm)')),
                  SizedBox(width: 160, child: _numberField(waistCtrl, 'Waist (cm)')),
                  SizedBox(width: 160, child: _numberField(hipCtrl, 'Hip (cm)')),
                  SizedBox(width: 160, child: _numberField(shoulderCtrl, 'Shoulder (cm)')),
                  SizedBox(width: 160, child: _numberField(sleeveCtrl, 'Sleeve (cm)')),
                  SizedBox(width: 160, child: _numberField(lengthCtrl, 'Length (cm)')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
