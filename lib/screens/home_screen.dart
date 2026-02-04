import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final titleController = TextEditingController();
  final addressController = TextEditingController();

  List<Map<String, String>> addresses = [];

  @override
  void initState() {
    super.initState();
    loadAddresses();
  }

  Future<void> loadAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('addresses');

    if (data != null) {
      List decoded = jsonDecode(data);
      setState(() {
        addresses = decoded
            .map<Map<String, String>>(
                (e) => {'title': e['title'], 'address': e['address']})
            .toList();
      });
    }
  }

  Future<void> saveAddress() async {
    if (titleController.text.isEmpty ||
        addressController.text.isEmpty) return;

    setState(() {
      addresses.add({
        'title': titleController.text,
        'address': addressController.text,
      });
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('addresses', jsonEncode(addresses));

    titleController.clear();
    addressController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Addresses'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Address Title'),
            ),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(labelText: 'Full Address'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: saveAddress,
              child: const Text('Done'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: addresses.isEmpty
                  ? const Center(child: Text('No addresses added'))
                  : ListView.builder(
                      itemCount: addresses.length,
                      itemBuilder: (context, index) {
                        return Card(
                          child: ListTile(
                            title: Text(addresses[index]['title']!),
                            subtitle: Text(addresses[index]['address']!),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

