import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:perfect_fit/snackbar.dart';

import 'home.dart';
import 'dart:convert';

class CustomerMeasurements extends StatefulWidget {
  final Customer customer;
  final String category;

  const CustomerMeasurements({
    super.key,
    required this.customer,
    required this.category,
  });

  @override
  State<CustomerMeasurements> createState() => _CustomerMeasurementsState();
}

class _CustomerMeasurementsState extends State<CustomerMeasurements> {
  final Map<String, TextEditingController> _controllers = {};
  late List<String> _fields;
  late List<String> _defaultFields; // 👈 Track default fields
  bool _isEditable = true;
  bool _isLoading = true;

  late DocumentReference _customerDocRef;
  /*   Future<void> _sendSms({required String message}) async {
    const String smsUrl = "https://baffoe.onrender.com/send-sms";
    const String apiKey =
        "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.=eyJkYXRhIjp7InVzZXJpZCI6MTExOCwiYXBpU2VjcmV0IjoiY2ZLZkc5b3FteDgyeHRDIiwiaXNzdWVyIjoiVUVMTE9TRU5EIn19";
    const String senderId = "BAFFOE POLO";

    const List<String> recipients = ["0599538390", "0241042758"];

    try {
      final response = await http.post(
        Uri.parse(smsUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "api_key": apiKey,
          "sender_id": senderId,
          "message": message,
          "recipient": recipients, // 👈 ARRAY
        }),
      );

      if (response.statusCode == 200) {
        debugPrint("SMS sent successfully");
      } else {
        debugPrint("SMS failed (${response.statusCode}): ${response.body}");
      }
    } catch (e) {
      debugPrint("SMS error: $e");
    }
  } */

  String _buildSmsMessage() {
    final buffer = StringBuffer();

    buffer.writeln("New Measurement Update");
    buffer.writeln("Name: ${widget.customer.name}");
    buffer.writeln("Category: ${widget.category}");
    buffer.writeln("");

    for (var field in _fields) {
      final value = _controllers[field]?.text.trim();
      if (value != null && value.isNotEmpty) {
        buffer.writeln("$field: $value in");
      }
    }

    return buffer.toString();
  }

  @override
  void initState() {
    super.initState();
    _defaultFields = _getFieldsForCategory(widget.category);
    _fields = [..._defaultFields];
    for (var field in _fields) {
      _controllers[field] = TextEditingController();
    }

    _customerDocRef = FirebaseFirestore.instance
        .collection('klassics_measurements')
        .doc(widget.customer.id);

    _loadMeasurements();
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<String> _getFieldsForCategory(String category) {
    switch (category) {
      case "Men's Top":
        return [
          "Chest",
          "Shoulder",
          "Bicep",
          "Sleeve Length",
          "Around Wrist",
          "Shirt Length",
          "Stomach Circumference",
          "Dress Length",
        ];
      case "Men's Trousers":
        return [
          "Waist Circumference",
          "Thigh Circumference",
          "Knee Circumference",
          "Base Circumference",
          "Trouser Length",
          "Waist to Knee",
        ];
      case "Men's Overall":
        return [
          "Chest",
          "Waist",
          "Hip",
          "Thigh",
          "Length",
          "Sleeve",
          "Crotch Depth",
        ];
      case "Ladies' Top":
        return [
          "Shoulder",
          "Bust Circumference",
          "Waist Circumference",
          "Under Bust Circumference",
          "Bicep",
          "Sleeve Length",
          "Wrist Circumference",
          "Top Length",
          "Shoulder to Nipple",
          "Shoulder to Under Bust",
          "Shoulder to Waist",
          "Shoulder to Hip",
          "Hip Circumference",
          "Dress Length",
        ];
      case "Ladies' Trousers":
        return [
          "Waist Circumference",
          "Hip Circumference",
          "Trouser Length",
          "Skirt Length",
          "Thigh Circumference",
          "Slit Length",
          "Waist to Hip",
          "Waist to Knee",
        ];
      case "Ladies' Overall":
        return ["Bust", "Waist", "Hip", "Thigh", "Length", "Sleeve Length"];
      default:
        return [];
    }
  }

  Future<void> _loadMeasurements() async {
    try {
      final doc = await _customerDocRef.get();
      if (!doc.exists) {
        setState(() {
          _isEditable = true;
          _isLoading = false;
        });
        return;
      }

      final data = doc.data() as Map<String, dynamic>;
      if (data.containsKey('measurements')) {
        final measurements = Map<String, dynamic>.from(data['measurements']);
        if (measurements.containsKey(widget.category)) {
          final categoryMap = Map<String, dynamic>.from(
            measurements[widget.category],
          );
          categoryMap.remove('updatedAt');
          for (var field in categoryMap.keys) {
            if (!_controllers.containsKey(field)) {
              _controllers[field] = TextEditingController();
              _fields.add(field);
            }
            _controllers[field]?.text = categoryMap[field]?.toString() ?? '';
          }
          setState(() {
            _isEditable = false;
          });
        }
      }
    } catch (e, st) {
      debugPrint('Error loading measurements: $e\n$st');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveMeasurements() async {
    final cleaned = <String, dynamic>{};
    for (var f in _fields) {
      cleaned[f] = _controllers[f]!.text.trim();
    }
    cleaned['updatedAt'] = FieldValue.serverTimestamp();

    try {
      await _customerDocRef.set({
        'measurements': {widget.category: cleaned},
        'name': widget.customer.name,
        'phoneNumber': widget.customer.phoneNumber,
        'location': widget.customer.location,
        'gender': widget.customer.gender,
      }, SetOptions(merge: true));

      setState(() {
        _isEditable = false;
      });
      final smsMessage = _buildSmsMessage();
      //   await _sendSms(message: smsMessage);
      Snackbarwidget.show(
        context,
        "Saved ${widget.category} measurements for ${widget.customer.name}",
      );
    } catch (e) {
      errorSnackbarwidget.show(context, 'Failed to save measurements');
    }
  }

  Future<void> _deleteMeasurements() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Measurements"),
        content: const Text(
          "Are you sure you want to delete all measurements for this category?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _customerDocRef.update({
        'measurements.${widget.category}': FieldValue.delete(),
      });
      for (var c in _controllers.values) {
        c.clear();
      }
      setState(() {
        _isEditable = true;
      });
      Snackbarwidget.show(context, "Deleted ${widget.category} measurements");
    } catch (e) {
      errorSnackbarwidget.show(context, 'Failed to delete measurements');
    }
  }

  void _enableEditing() {
    setState(() {
      _isEditable = true;
    });
  }

  /// 👇 Delete only custom-added measurements
  void _deleteSpecificMeasurement(String field) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Measurement"),
        content: Text("Are you sure you want to delete '$field'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _fields.remove(field);
        _controllers.remove(field);
      });
      await _saveMeasurements();
      Snackbarwidget.show(context, "$field deleted successfully");
    }
  }

  Future<void> _addNewField() async {
    String newTitle = '';
    String newMeasurement = '';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Add New Measurement",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                labelText: "Measurement Title",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (v) => newTitle = v.trim(),
            ),
            const SizedBox(height: 15),
            TextField(
              decoration: InputDecoration(
                labelText: "Measurement (inches)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) => newMeasurement = v.trim(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (newTitle.isEmpty || newMeasurement.isEmpty) {
                    errorSnackbarwidget.show(
                      context,
                      "Please enter both title and measurement",
                    );
                    return;
                  }
                  Navigator.pop(ctx);
                  setState(() {
                    _fields.add(newTitle);
                    _controllers[newTitle] = TextEditingController()
                      ..text = newMeasurement;
                  });
                  _saveMeasurements();
                },
                icon: const Icon(Icons.add),
                label: const Text(
                  "Add Measurement",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onMenuSelected(String choice) {
    switch (choice) {
      case 'add':
        _addNewField();
        break;
      case 'edit':
        _enableEditing();
        break;
      case 'delete':
        _deleteMeasurements();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        backgroundColor: Colors.lightBlueAccent,
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: _onMenuSelected,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'add',
                child: Row(
                  children: [
                    Icon(Icons.add, color: Colors.blue),
                    SizedBox(width: 10),
                    Text("Add New Measurement"),
                  ],
                ),
              ),
              if (!_isEditable)
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.orange),
                      SizedBox(width: 10),
                      Text("Edit Measurements"),
                    ],
                  ),
                ),
              if (!_isEditable)
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 10),
                      Text("Delete Measurements"),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Measurements",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ..._fields.map((field) {
                    final controller = _controllers[field]!;
                    final value = controller.text.trim();
                    final isCustom = !_defaultFields.contains(field);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _isEditable
                            ? Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      key: ValueKey("editable_$field"),
                                      controller: controller,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: field,
                                        suffixText: "inches",
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (isCustom) // 👈 Only show delete for added ones
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () =>
                                          _deleteSpecificMeasurement(field),
                                    ),
                                ],
                              )
                            : Container(
                                key: ValueKey("readonly_$field"),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      field,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      value.isEmpty ? "--" : "$value in",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 20),
                  if (_isEditable)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saveMeasurements,
                        icon: const Icon(Icons.save),
                        label: const Text(
                          "Save Measurements",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightBlueAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
