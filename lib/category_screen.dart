import 'package:flutter/material.dart';
import 'customer_measurements.dart';
import 'home.dart';

class CategoryScreen extends StatelessWidget {
  final Customer customer;
  const CategoryScreen({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    final isMale = customer.gender.toLowerCase() == 'male';

    final categories = isMale
        ? [
            {'title': "Men's Top", 'image': 'assets/images/mens-top.png'},
            {'title': "Men's Trousers", 'image': 'assets/images/trousers.png'},
            //   {'title': "Men's Overall", 'image': 'assets/images/trousers.png'},
          ]
        : [
            {'title': "Ladies' Top", 'image': 'assets/images/ladies-top.png'},
            {
              'title': "Ladies' Trousers",
              'image': 'assets/images/ladies-trousers.png',
            },
            //  {'title': "Ladies' Overall", 'image': 'assets/images/dress.png'},
          ];

    return Scaffold(
      appBar: AppBar(
        title: Text("${customer.name}"),
        backgroundColor: Colors.lightBlueAccent,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final item = categories[index];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CustomerMeasurements(
                      customer: customer,
                      category: item['title']!,
                    ),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade100, Colors.blue.shade50],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      item['image']!,
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item['title']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
