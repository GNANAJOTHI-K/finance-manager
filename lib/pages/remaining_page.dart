import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RemainingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Remaining Amount')),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('members').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return CircularProgressIndicator();

          var docs = snapshot.data!.docs;
          double totalRemaining = 0;

          for (var doc in docs) {
            totalRemaining += (doc['remainingAmount'] ?? 0).toDouble();
          }

          return Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Total Remaining Amount: ${totalRemaining.toStringAsFixed(2)}',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var member = docs[index];
                      return ListTile(
                        title: Text(member['name']),
                        trailing: Text(
                            member['remainingAmount'].toStringAsFixed(2)),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
