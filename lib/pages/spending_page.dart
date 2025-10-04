import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SpendingPage extends StatefulWidget {
  @override
  State<SpendingPage> createState() => _SpendingPageState();
}

class _SpendingPageState extends State<SpendingPage> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  void addSpending() async {
    double amount = double.tryParse(_amountController.text.trim()) ?? 0;
    String desc = _descController.text.trim();

    if (amount <= 0 || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enter valid amount and description')),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('spendings').add({
      'amount': amount,
      'description': desc,
      'date': DateTime.now(),
    });

    _amountController.clear();
    _descController.clear();

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Spending Added')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Total Spent')),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _descController,
              decoration: InputDecoration(labelText: 'Description'),
            ),
            SizedBox(height: 15),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Amount'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: addSpending,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: Text('Add Spending', style: TextStyle(color: Colors.white)),
            ),
            SizedBox(height: 20),
            Expanded(
              child: StreamBuilder(
                stream:
                    FirebaseFirestore.instance.collection('spendings').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return CircularProgressIndicator();
                  var docs = snapshot.data!.docs;
                  double total = 0;
                  for (var doc in docs) {
                    total += (doc['amount'] ?? 0).toDouble();
                  }
                  return Column(
                    children: [
                      Text('Total Spent: ${total.toStringAsFixed(2)}',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Expanded(
                        child: ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            var item = docs[index];
                            return ListTile(
                              title: Text(item['description']),
                              trailing:
                                  Text(item['amount'].toStringAsFixed(2)),
                            );
                          },
                        ),
                      )
                    ],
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
