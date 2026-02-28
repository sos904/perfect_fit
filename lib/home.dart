/* import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:klassics_measurements/category_screen.dart';
import 'package:klassics_measurements/snackbar.dart';
import 'customer_measurements.dart';

class Customer {
  final String id;
  final String name;
  final String phoneNumber;
  final String location;
  final String gender;

  const Customer({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.location,
    required this.gender,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'location': location,
      'gender': gender,
    };
  }

  factory Customer.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Customer(
      id: doc.id,
      name: data['name'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      location: data['location'] ?? '',
      gender: data['gender'] ?? '',
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final CollectionReference _customersRef = FirebaseFirestore.instance
      .collection('klassics_measurements');

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  String _selectedGender = 'Male';
  bool _isLoading = false;

  List<Customer> _allCustomers = [];
  List<Customer> _filteredCustomers = [];

  @override
  void initState() {
    super.initState();
    _fetchCustomers();
    _searchController.addListener(_filterCustomers);
  }

  Future<void> _fetchCustomers() async {
    _customersRef.snapshots().listen((snapshot) {
      final customers = snapshot.docs
          .map((doc) => Customer.fromDoc(doc))
          .toList();
      setState(() {
        _allCustomers = customers;
        _filteredCustomers = customers;
      });
    });
  }

  void _filterCustomers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCustomers = _allCustomers.where((c) {
        return c.name.toLowerCase().contains(query) ||
            c.phoneNumber.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _showAddCustomerSheet({Customer? existingCustomer}) {
    final isEditing = existingCustomer != null;

    if (isEditing) {
      _nameController.text = existingCustomer.name;
      _phoneController.text = existingCustomer.phoneNumber;
      _locationController.text = existingCustomer.location;
      _selectedGender = existingCustomer.gender;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        bool localLoading = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> handleSave() async {
              final name = _nameController.text.trim();
              final phone = _phoneController.text.trim();
              final location = _locationController.text.trim();

              // ✅ Check for empty fields
              if (name.isEmpty || phone.isEmpty || location.isEmpty) {
                /*   ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Please fill in all fields before proceeding.",
                    ),
                    backgroundColor: Colors.redAccent,
                  ),
                ); */

                return;
              }

              setModalState(() => localLoading = true);

              try {
                if (isEditing) {
                  await _customersRef.doc(existingCustomer!.id).update({
                    'name': name,
                    'phoneNumber': phone,
                    'location': location,
                    'gender': _selectedGender,
                  });

                  if (context.mounted) {
                    /*   ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("$name updated successfully")),
                    ); */

                    Snackbarwidget.show(context, "$name updated successfully");
                  }
                } else {
                  await _customersRef.add({
                    'name': name,
                    'phoneNumber': phone,
                    'location': location,
                    'gender': _selectedGender,
                    'createdAt': FieldValue.serverTimestamp(),
                  });

                  if (context.mounted) {
                    /*  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("$name added successfully")),
                    ); */
                    Snackbarwidget.show(context, "$name added successfully");
                  }
                }

                // ✅ Close bottom sheet after success
                if (context.mounted) Navigator.pop(context);
              } catch (e) {
                /*  ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Error: $e"))); */
                errorSnackbarwidget.show(context, "Error: $e");
              } finally {
                setModalState(() => localLoading = false);
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEditing ? "Edit Customer" : "Add New Customer",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: "Customer Name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: "Location",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedGender,
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(
                          value: 'Female',
                          child: Text('Female'),
                        ),
                      ],
                      onChanged: (value) {
                        setModalState(() => _selectedGender = value!);
                      },
                      decoration: const InputDecoration(
                        labelText: "Gender",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: localLoading ? null : handleSave,
                        icon: localLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                isEditing ? Icons.save : Icons.person_add_alt_1,
                              ),
                        label: Text(
                          localLoading
                              ? "Please wait..."
                              : isEditing
                              ? "Update"
                              : "Add Customer",
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightBlueAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      // ✅ Reset fields after closing
      _nameController.clear();
      _phoneController.clear();
      _locationController.clear();
      _selectedGender = 'Male';
    });
  }

  Future<void> _addCustomer() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final location = _locationController.text.trim();

    if (name.isEmpty || phone.isEmpty || location.isEmpty) {
      /*   ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      ); */

      errorSnackbarwidget.show(context, "Please fill in all fields");
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _customersRef.add({
        'name': name,
        'phoneNumber': phone,
        'location': location,
        'gender': _selectedGender,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pop(context);
      /*  ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("$name added successfully"))); */

      Snackbarwidget.show(context, "$name added successfully");
    } catch (e) {
      if (mounted) {
        /*   ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error adding customer: $e"))); */

        errorSnackbarwidget.show(context, "Error adding customer: $e");
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateCustomer(Customer customer) async {
    setState(() => _isLoading = true);
    try {
      await _customersRef.doc(customer.id).update({
        'name': _nameController.text.trim(),
        'phoneNumber': _phoneController.text.trim(),
        'location': _locationController.text.trim(),
        'gender': _selectedGender,
      });

      if (!mounted) return;
      Navigator.pop(context);
      
      Snackbarwidget.show(context, "${customer.name} updated successfully");
    } catch (e) {
      if (mounted) {
  

        errorSnackbarwidget.show(context, "Error updating customer: $e");
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmDeleteCustomer(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to delete $name?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _customersRef.doc(id).delete();
        if (mounted) {
          Snackbarwidget.show(context, "$name deleted successfully");
        }
      } catch (e) {
        if (mounted) {
          errorSnackbarwidget.show(context, "Error deleting: $e");
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          "Customers",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.lightBlueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            onPressed: () => _showAddCustomerSheet(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by name or phone...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _customersRef
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No customers found.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                final customers = snapshot.data!.docs
                    .map((doc) => Customer.fromDoc(doc))
                    .where((c) {
                      final query = _searchController.text.toLowerCase();
                      return c.name.toLowerCase().contains(query) ||
                          c.phoneNumber.toLowerCase().contains(query);
                    })
                    .toList();

                if (customers.isEmpty) {
                  return const Center(
                    child: Text(
                      "No matching results.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: customers.length,
                  itemBuilder: (context, index) {
                    final customer = customers[index];
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade50,
                          child: Text(
                            customer.name[0].toUpperCase(),
                            style: TextStyle(color: Colors.blue.shade700),
                          ),
                        ),
                        title: Text(
                          customer.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Phone: ${customer.phoneNumber}\nLocation: ${customer.location}\nGender: ${customer.gender}",
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showAddCustomerSheet(existingCustomer: customer);
                            } else if (value == 'delete') {
                              _confirmDeleteCustomer(
                                customer.id,
                                customer.name,
                              );
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, color: Colors.blue),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Delete'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CategoryScreen(customer: customer),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
 */

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:perfect_fit/category_screen.dart';
import 'package:perfect_fit/snackbar.dart';

import 'customer_measurements.dart';

class Customer {
  final String id;
  final String name;
  final String phoneNumber;
  final String location;
  final String gender;
  final Timestamp? createdAt;

  const Customer({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.location,
    required this.gender,
    this.createdAt,
  });

  factory Customer.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Customer(
      id: doc.id,
      name: data['name'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      location: data['location'] ?? '',
      gender: data['gender'] ?? '',
      createdAt: data['createdAt'],
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final CollectionReference _customersRef = FirebaseFirestore.instance
      .collection('klassics_measurements_new');

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  String _selectedGender = 'Male';

  static const int _pageSize = 20;
  DocumentSnapshot? _lastDoc;
  bool _hasMore = true;
  bool _isFetching = false;

  final List<Customer> _customers = [];
  List<Customer> _filteredCustomers = [];
  Future<void> _refreshCustomers() async {
    _lastDoc = null;
    _hasMore = true;
    _customers.clear();
    _filteredCustomers.clear();
    await _fetchCustomers();
  }

  @override
  void initState() {
    super.initState();
    _fetchCustomers();
    _searchController.addListener(_filterCustomers);
  }

  Future<bool> _confirmDeleteCustomer(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to delete $name?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _customersRef.doc(id).delete();

        // 🔥 REMOVE FROM LOCAL LISTS
        setState(() {
          _customers.removeWhere((c) => c.id == id);
          _filteredCustomers.removeWhere((c) => c.id == id);
        });

        if (mounted) {
          Snackbarwidget.show(context, "$name deleted successfully");
        }

        return true;
      } catch (e) {
        if (mounted) {
          errorSnackbarwidget.show(context, "Error deleting: $e");
        }
      }
    }

    return false;
  }

  String _formatDateTime(Timestamp? ts) {
    if (ts == null) return "—";
    final d = ts.toDate();
    return "${d.day}/${d.month}/${d.year} • "
        "${d.hour.toString().padLeft(2, '0')}:"
        "${d.minute.toString().padLeft(2, '0')}";
  }

  Future<void> _fetchCustomers({bool loadMore = false}) async {
    if (_isFetching || !_hasMore) return;

    setState(() => _isFetching = true);

    Query query = _customersRef
        .orderBy('createdAt', descending: true)
        .limit(_pageSize);

    if (loadMore && _lastDoc != null) {
      query = query.startAfterDocument(_lastDoc!);
    }

    final snapshot = await query.get();

    if (snapshot.docs.isNotEmpty) {
      _lastDoc = snapshot.docs.last;
    }

    if (snapshot.docs.length < _pageSize) {
      _hasMore = false;
    }

    final newCustomers = snapshot.docs.map((d) => Customer.fromDoc(d)).toList();

    setState(() {
      _customers.addAll(newCustomers);
      _filteredCustomers = List.from(_customers);
    });

    _isFetching = false;
  }

  void _filterCustomers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCustomers = _customers.where((c) {
        return c.name.toLowerCase().contains(query) ||
            c.phoneNumber.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _showAddCustomerSheet({Customer? existingCustomer}) {
    final isEditing = existingCustomer != null;

    if (isEditing) {
      _nameController.text = existingCustomer.name;
      _phoneController.text = existingCustomer.phoneNumber;
      _locationController.text = existingCustomer.location;
      _selectedGender = existingCustomer.gender;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        bool localLoading = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> handleSave() async {
              final name = _nameController.text.trim();
              final phone = _phoneController.text.trim();
              final location = _locationController.text.trim();

              // ✅ Check for empty fields
              if (name.isEmpty || phone.isEmpty || location.isEmpty) {
                return;
              }

              setModalState(() => localLoading = true);

              try {
                if (isEditing) {
                  await _customersRef.doc(existingCustomer!.id).update({
                    'name': name,
                    'phoneNumber': phone,
                    'location': location,
                    'gender': _selectedGender,
                  });

                  if (context.mounted) {
                    /*   ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("$name updated successfully")),
                    ); */

                    Snackbarwidget.show(context, "$name updated successfully");
                  }
                } else {
                  await _customersRef.add({
                    'name': name,
                    'phoneNumber': phone,
                    'location': location,
                    'gender': _selectedGender,
                    'createdAt': FieldValue.serverTimestamp(),
                  });

                  if (context.mounted) {
                    /*  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("$name added successfully")),
                    ); */
                    Snackbarwidget.show(context, "$name added successfully");
                  }
                }

                // ✅ Close bottom sheet after success
                if (context.mounted) {
                  Navigator.pop(context);
                  await _refreshCustomers(); // 👈 auto refresh
                }
              } catch (e) {
                /*  ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Error: $e"))); */
                errorSnackbarwidget.show(context, "Error: $e");
              } finally {
                setModalState(() => localLoading = false);
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEditing ? "Edit Customer" : "Add New Customer",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: "Customer Name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: "Location",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: "Gender",
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedGender,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                              value: 'Male',
                              child: Text('Male'),
                            ),
                            DropdownMenuItem(
                              value: 'Female',
                              child: Text('Female'),
                            ),
                          ],
                          onChanged: (value) {
                            setModalState(() => _selectedGender = value!);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: localLoading ? null : handleSave,
                        icon: localLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                isEditing ? Icons.save : Icons.person_add_alt_1,
                              ),
                        label: Text(
                          localLoading
                              ? "Please wait..."
                              : isEditing
                              ? "Update"
                              : "Add Customer",
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightBlueAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      // ✅ Reset fields after closing
      _nameController.clear();
      _phoneController.clear();
      _locationController.clear();
      _selectedGender = 'Male';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          "Customers",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.lightBlueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            onPressed: () => _showAddCustomerSheet(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by name or phone...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (scroll) {
                if (scroll.metrics.pixels == scroll.metrics.maxScrollExtent &&
                    _hasMore) {
                  _fetchCustomers(loadMore: true);
                }
                return false;
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _filteredCustomers.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _filteredCustomers.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final customer = _filteredCustomers[index];

                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade50,
                        child: Text(
                          customer.name[0].toUpperCase(),
                          style: TextStyle(color: Colors.blue.shade700),
                        ),
                      ),
                      title: Text(
                        customer.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Phone: ${customer.phoneNumber}"),
                          Text("Location: ${customer.location}"),
                          Text("Gender: ${customer.gender}"),
                          const SizedBox(height: 4),
                          Text(
                            "Added: ${_formatDateTime(customer.createdAt)}",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showAddCustomerSheet(existingCustomer: customer);
                          } else if (value == 'delete') {
                            _confirmDeleteCustomer(customer.id, customer.name);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit, color: Colors.blue),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Delete'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryScreen(customer: customer),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
