import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'home_page.dart'; // Make sure this path points to your HomePage

class AddMemberPage extends StatefulWidget {
  @override
  State<AddMemberPage> createState() => _AddMemberPageState();
}

class _AddMemberPageState extends State<AddMemberPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _principalController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  void addMember() async {
    String name = _nameController.text.trim();
    String phone = _phoneController.text.trim();
    double principal = double.tryParse(_principalController.text.trim()) ?? 0;
    String address = _addressController.text.trim();

    if (name.isEmpty || phone.isEmpty || principal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enter valid Name, Phone, and Principal Amount')),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('members').add({
      'name': name,
      'phone': phone,
      'principalAmount': principal,
      'remainingAmount': principal,
      'address': address,
      'collectionHistory': [],
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Member Added Successfully')),
    );

    _nameController.clear();
    _phoneController.clear();
    _principalController.clear();
    _addressController.clear();

    // Redirect to HomePage
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => HomePage()),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.deepPurple.withOpacity(0.05),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.deepPurple, width: 2),
      ),
      labelStyle: TextStyle(color: Colors.deepPurple),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Add Member'),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurpleAccent.withOpacity(0.1), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurpleAccent.withOpacity(0.2),
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: _inputDecoration('Name'),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration('Phone Number'),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _principalController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Principal Amount')
                      .copyWith(prefixText: '₹ '),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _addressController,
                  decoration: _inputDecoration('Address (Optional)'),
                ),
                SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [const Color.fromARGB(255, 118, 77, 189), Colors.deepPurpleAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurpleAccent.withOpacity(0.4),
                        blurRadius: 10,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: addMember,
                    icon: Icon(Icons.person_add, color: Colors.white),
                    label: Text('Add Member', style: TextStyle(color: Colors.white, fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
