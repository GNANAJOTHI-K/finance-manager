import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateCollectionPage extends StatefulWidget {
  final String memberId;
  final String memberName;
  final double principalAmount;
  final double remainingAmount;
  final String phone;
  final String address;

  UpdateCollectionPage({
    required this.memberId,
    required this.memberName,
    required this.principalAmount,
    required this.remainingAmount,
    required this.phone,
    required this.address,
  });

  @override
  State<UpdateCollectionPage> createState() => _UpdateCollectionPageState();
}

class _UpdateCollectionPageState extends State<UpdateCollectionPage> {
  final TextEditingController _amountController = TextEditingController();
  List<Map<String, dynamic>> collectionHistory = [];
  double remainingAmount = 0;

  @override
  void initState() {
    super.initState();
    remainingAmount = widget.remainingAmount;
    fetchMemberHistory();
  }

  Future<void> fetchMemberHistory() async {
    var doc = await FirebaseFirestore.instance
        .collection('members')
        .doc(widget.memberId)
        .get();
    List history = doc['collectionHistory'] ?? [];
    setState(() {
      collectionHistory = history.map<Map<String, dynamic>>((e) {
        return {
          'date': (e['date'] as Timestamp).toDate(),
          'amountCollected': (e['amountCollected'] ?? 0).toDouble(),
        };
      }).toList().reversed.toList();
    });
  }

  /// 🔹 Update collection
  void updateCollection() async {
    double collected = double.tryParse(_amountController.text.trim()) ?? 0;

    if (collected <= 0 || collected > remainingAmount) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    var memberRef =
        FirebaseFirestore.instance.collection('members').doc(widget.memberId);

    await memberRef.update({
      'remainingAmount': remainingAmount - collected,
      'collectionHistory': FieldValue.arrayUnion([
        {'date': Timestamp.now(), 'amountCollected': collected}
      ]),
    });

    setState(() {
      remainingAmount -= collected;
      collectionHistory.insert(0, {
        'date': DateTime.now(),
        'amountCollected': collected,
      });
      _amountController.clear();
    });

    // 🔹 Show summary popup instead of snackbar
    _showUpdateSummary(collected);
  }

  /// 🔹 Popup after update
  void _showUpdateSummary(double collected) {
    double totalCollected = widget.principalAmount - remainingAmount;

    String message =
        "Collection Updated ✅\n"
        "Member: ${widget.memberName}\n"
        "Added this time: ₹${collected.toStringAsFixed(2)}\n"
        "Total Principal: ₹${widget.principalAmount.toStringAsFixed(2)}\n"
        "Total Collected: ₹${totalCollected.toStringAsFixed(2)}\n"
        "Remaining Balance: ₹${remainingAmount.toStringAsFixed(2)}";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Collection Updated"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK", style: TextStyle(color: Colors.deepPurple)),
          ),
          TextButton(
            onPressed: () async {
              // 🔹 Open SMS app with member phone + prefilled message
              final Uri smsUri = Uri.parse("sms:${widget.phone}?body=${Uri.encodeComponent(message)}");
              if (await canLaunchUrl(smsUri)) {
                await launchUrl(smsUri);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Could not open SMS app")),
                );
              }
            },
            child: Text("Send as SMS", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  void deleteMember() async {
    bool confirm = false;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Member'),
        content: Text('Are you sure you want to delete ${widget.memberName}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              confirm = true;
              Navigator.pop(context);
            },
            child: Text(
              'Delete',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm) {
      await FirebaseFirestore.instance
          .collection('members')
          .doc(widget.memberId)
          .delete();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Member Deleted')));
      Navigator.pop(context);
    }
  }

  String _monthAbbr(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    double collectedPercentage =
        ((widget.principalAmount - remainingAmount) / widget.principalAmount)
            .clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Collect from ${widget.memberName}'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
              onPressed: deleteMember,
              icon: Icon(Icons.delete, color: Colors.white)),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Purple Member Info Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.deepPurpleAccent.withOpacity(0.8),
                    Colors.deepPurple
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.memberName,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  SizedBox(height: 8),
                  Text('Phone: ${widget.phone} | Address: ${widget.address}',
                      style: TextStyle(fontSize: 16, color: Colors.white70)),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Principal Amount Circular
                      Column(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 80,
                                height: 80,
                                child: CircularProgressIndicator(
                                  value: 1.0,
                                  backgroundColor: Colors.white24,
                                  color: Colors.white70,
                                  strokeWidth: 8,
                                ),
                              ),
                              Text(
                                  '₹${widget.principalAmount.toStringAsFixed(0)}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      fontSize: 16)),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text('Principal',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                      // Remaining Amount Circular
                      Column(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 80,
                                height: 80,
                                child: CircularProgressIndicator(
                                  value: collectedPercentage,
                                  backgroundColor: Colors.white24,
                                  color:
                                      const Color.fromARGB(255, 72, 227, 78),
                                  strokeWidth: 8,
                                ),
                              ),
                              Text('₹${remainingAmount.toStringAsFixed(0)}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      fontSize: 16)),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text('Remaining',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Update Collection Card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Amount Collected',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        prefixText: '₹',
                      ),
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: updateCollection,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: EdgeInsets.symmetric(
                            horizontal: 60, vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      child: Text('Update Collection',
                          style:
                              TextStyle(fontSize: 18, color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Payment History
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Payment History',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 10),
            collectionHistory.isEmpty
                ? Text('No payments yet',
                    style: TextStyle(color: Colors.grey[700]))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: collectionHistory.length,
                    itemBuilder: (context, index) {
                      var entry = collectionHistory[index];
                      DateTime date = entry['date'];
                      double amount = entry['amountCollected'];
                      return Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        margin: EdgeInsets.symmetric(vertical: 4),
                        elevation: 2,
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 16, horizontal: 20),
                          leading: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.deepPurpleAccent,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('${date.day}',
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                SizedBox(height: 4),
                                Text('${_monthAbbr(date.month)} ${date.year}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white70)),
                              ],
                            ),
                          ),
                          title: Text('₹${amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple)),
                          subtitle: Text('Paid Successfully',
                              style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w500)),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
