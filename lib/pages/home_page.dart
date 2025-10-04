import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_member_page.dart';
import 'update_collection_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'login_page.dart'; // Ensure you have LoginPage implemented

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double todayCollection = 0;
  double weekCollection = 0;
  double totalPrincipal = 0;
  double totalCollected = 0;
  double totalRemaining = 0;
  int totalMembers = 0;

  List<Map<String, dynamic>> membersList = [];

  @override
  void initState() {
    super.initState();
    fetchStats();
  }

  Future<void> fetchStats() async {
    DateTime today = DateTime.now();
    DateTime weekStart = today.subtract(Duration(days: today.weekday - 1));

    final membersSnapshot =
        await FirebaseFirestore.instance.collection('members').get();
    totalMembers = membersSnapshot.docs.length;

    double todaySum = 0;
    double weekSum = 0;
    totalPrincipal = 0;
    totalCollected = 0;
    totalRemaining = 0;

    membersList.clear();

    for (var doc in membersSnapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      List collectionHistory = data['collectionHistory'] ?? [];
      double principalAmount = (data['principalAmount'] ?? 0).toDouble();
      double remainingAmount =
          (data['remainingAmount'] ?? principalAmount).toDouble();

      totalPrincipal += principalAmount;
      double collectedSoFar = principalAmount - remainingAmount;
      totalCollected += collectedSoFar;

      Map<String, dynamic> memberData = {
        'id': doc.id,
        'name': data['name'] ?? 'Unnamed',
        'phone': data['phone'] ?? 'N/A',
        'address': data['address'] ?? 'N/A',
        'principalAmount': principalAmount,
        'remainingAmount': remainingAmount,
        'collectionHistory': collectionHistory,
        'addedAt': data['addedAt'] ?? Timestamp.now(),
      };

      membersList.add(memberData);

      for (var entry in collectionHistory) {
        if (entry['date'] == null || entry['amountCollected'] == null)
          continue;
        DateTime entryDate = (entry['date'] as Timestamp).toDate();
        double amount = (entry['amountCollected'] ?? 0).toDouble();

        if (entryDate.year == today.year &&
            entryDate.month == today.month &&
            entryDate.day == today.day) {
          todaySum += amount;
        }

        if (entryDate.isAfter(weekStart.subtract(Duration(seconds: 1))) &&
            entryDate.isBefore(today.add(Duration(days: 1)))) {
          weekSum += amount;
        }
      }
    }

    totalRemaining = totalPrincipal - totalCollected;

    setState(() {
      todayCollection = todaySum;
      weekCollection = weekSum;
    });
  }

  void navigateToAddMember() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddMemberPage()),
    ).then((_) => fetchStats());
  }

  void showMemberDetails(Map<String, dynamic> member) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UpdateCollectionPage(
          memberId: member['id'],
          memberName: member['name'],
          principalAmount: member['principalAmount'],
          remainingAmount: member['remainingAmount'],
          phone: member['phone'],
          address: member['address'] ?? '',
        ),
      ),
    ).then((_) => fetchStats());
  }

  void logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => LoginPage()));
  }

  Widget collectionSummaryCard() {
    double collectedPercent =
        totalPrincipal == 0 ? 0 : (totalCollected / totalPrincipal);
    double remainingPercent =
        totalPrincipal == 0 ? 0 : (totalRemaining / totalPrincipal);

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurpleAccent, Colors.deepPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Collection Summary"
          ,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text("Total: ₹${totalPrincipal.toStringAsFixed(2)}",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: (collectedPercent * 100).toInt(),
                child: Container(
                  height: 20,
                  decoration: BoxDecoration(
                      color: Colors.greenAccent,
                      borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(10),
                          right: collectedPercent == 1 ? Radius.circular(10) : Radius.zero)),
                ),
              ),
              Expanded(
                flex: (remainingPercent * 100).toInt(),
                child: Container(
                  height: 20,
                  decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(10),
                          left: remainingPercent == 1 ? Radius.circular(10) : Radius.zero)),
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Collected: ₹${totalCollected.toStringAsFixed(2)}",
                  style: TextStyle(color: Colors.white)),
              Text("Remaining: ₹${totalRemaining.toStringAsFixed(2)}",
                  style: TextStyle(color: Colors.white)),
            
            ],
          ),
        ],
      ),
    );
  }

  Widget dashboardCard(
      IconData icon, String title, double value, Color startColor, Color endColor,
      {VoidCallback? onDownload, double height = 75}) {
    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [startColor.withOpacity(0.8), endColor.withOpacity(0.9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white24,
            child: Icon(icon, size: 22, color: Colors.white),
          ),
          SizedBox(width: 14),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white70)),
              SizedBox(height: 4),
              Text('₹${value.toStringAsFixed(2)}',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          Spacer(),
          if (onDownload != null)
            IconButton(
                onPressed: onDownload,
                icon: Icon(Icons.download, color: Colors.white))
        ],
      ),
    );
  }

  // DAILY PDF
  void generateDailyReport() async {
    final pdf = pw.Document();
    DateTime today = DateTime.now();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Daily Collection Report",
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text("Date: ${today.day}-${today.month}-${today.year}"),
              pw.SizedBox(height: 12),
              pw.Text("Summary:"),
              pw.Bullet(text: "Total Principal: ₹${totalPrincipal.toStringAsFixed(2)}"),
              pw.Bullet(text: "Collected: ₹${totalCollected.toStringAsFixed(2)}"),
              pw.Bullet(text: "Remaining: ₹${totalRemaining.toStringAsFixed(2)}"),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: ["Name", "Phone", "Address", "Amount Paid Today", "Remaining"],
                data: membersList.map((m) {
                  double todayAmount = 0;
                  for (var entry in m['collectionHistory']) {
                    DateTime entryDate = (entry['date'] as Timestamp).toDate();
                    if (entryDate.year == today.year &&
                        entryDate.month == today.month &&
                        entryDate.day == today.day) {
                      todayAmount += (entry['amountCollected'] ?? 0).toDouble();
                    }
                  }
                  double remaining = m['principalAmount'] - todayAmount;
                  return [
                    m['name'],
                    m['phone'],
                    m['address'],
                    '₹${todayAmount.toStringAsFixed(2)}',
                    '₹${remaining.toStringAsFixed(2)}'
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  // WEEKLY PDF
  void generateWeeklyReport() async {
    DateTime today = DateTime.now();
    DateTime weekStart = today.subtract(Duration(days: today.weekday - 1));
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Weekly Collection Report",
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text(
                  "Week: ${weekStart.day}-${weekStart.month}-${weekStart.year} to ${today.day}-${today.month}-${today.year}"),
              pw.SizedBox(height: 12),
              pw.Text("Summary:"),
              pw.Bullet(text: "Total Principal: ₹${totalPrincipal.toStringAsFixed(2)}"),
              pw.Bullet(text: "Collected: ₹${totalCollected.toStringAsFixed(2)}"),
              pw.Bullet(text: "Remaining: ₹${totalRemaining.toStringAsFixed(2)}"),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: ["Name", "Phone", "Address", "Amount Paid This Week", "Remaining"],
                data: membersList.map((m) {
                  double weekAmount = 0;
                  for (var entry in m['collectionHistory']) {
                    DateTime entryDate = (entry['date'] as Timestamp).toDate();
                    if (entryDate.isAfter(weekStart.subtract(Duration(seconds: 1))) &&
                        entryDate.isBefore(today.add(Duration(days: 1)))) {
                      weekAmount += (entry['amountCollected'] ?? 0).toDouble();
                    }
                  }
                  double remaining = m['principalAmount'] - weekAmount;
                  return [
                    m['name'],
                    m['phone'],
                    m['address'],
                    '₹${weekAmount.toStringAsFixed(2)}',
                    '₹${remaining.toStringAsFixed(2)}'
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  // TOTAL MEMBERS PDF
  void generateMembersReport() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Members List",
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: ["Name", "Phone", "Address", "Remaining Amount"],
                data: membersList.map((m) => [
                  m['name'],
                  m['phone'],
                  m['address'],
                  '₹${m['remainingAmount'].toStringAsFixed(2)}'
                ]).toList(),
              ),
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Finanzy Dashboard'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            onPressed: logout,
            icon: Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            collectionSummaryCard(),
            SizedBox(height: 16),
            dashboardCard(Icons.today, "Today's Collection", todayCollection,
                Colors.purpleAccent, Colors.deepPurple,
                onDownload: generateDailyReport),
            SizedBox(height: 10),
            dashboardCard(Icons.calendar_view_week, "This Week Collection", weekCollection,
                Colors.orangeAccent, Colors.deepOrange,
                onDownload: generateWeeklyReport),
            SizedBox(height: 10),
            dashboardCard(Icons.people, "Total Members", totalMembers.toDouble(),
                Colors.greenAccent, Colors.teal,
                onDownload: generateMembersReport),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: navigateToAddMember,
              icon: Icon(Icons.person_add, color: Colors.white, size: 26),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Text(
                  'Add Member',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
                padding: EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
            SizedBox(height: 20),
            Text('Members List',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: membersList.length,
              itemBuilder: (context, index) {
                var member = membersList[index];
                return GestureDetector(
                  onTap: () => showMemberDetails(member),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    margin: EdgeInsets.symmetric(vertical: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.purpleAccent.withOpacity(0.3), Colors.deepPurple.withOpacity(0.3)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(member['name'],
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18)),
                                Text(
                                    'Remaining ₹${member['remainingAmount'].toStringAsFixed(2)}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.purple,
                                        fontSize: 16)),
                              ],
                            ),
                            SizedBox(height: 6),
                            Text(
                                'Phone: ${member['phone']} | Address: ${member['address'] ?? "N/A"}',
                                style: TextStyle(color: Colors.grey[700])),
                          ],
                        ),
                      ),
                    ),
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
