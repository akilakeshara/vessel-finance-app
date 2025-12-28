import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'database_helper.dart';

void main() {
  runApp(const VesselApp());
}

class VesselApp extends StatelessWidget {
  const VesselApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vessel Finance',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF0F2F5),
        useMaterial3: true,
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
      ),
      home: const MainDashboard(),
    );
  }
}

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _currentIndex = 0;

  void _switchTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeScreen(onNavigate: _switchTab),
      const EntryScreen(),
      const HistoryScreen(),
      const AnalysisScreen(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _switchTab,
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'New Trip'),
          NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'History'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Analysis'),
        ],
      ),
    );
  }
}

// ================= TAB 1: HOME SCREEN =================

class HomeScreen extends StatelessWidget {
  final Function(int) onNavigate;
  final NumberFormat fmt = NumberFormat('#,##0');

  HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Vessel Finance",
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: FutureBuilder<List<TripData>>(
        future: DatabaseHelper.instance.getAllTrips(),
        builder: (context, snapshot) {
          double recentOwnerShare = 0;
          double recentSalary = 0;
          List<TripData> recentTrips = [];

          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            var allTrips = snapshot.data!;
            allTrips.sort((a, b) => b.date.compareTo(a.date));

            final newestTrip = allTrips.first;
            recentOwnerShare = newestTrip.crewShare;
            recentSalary = newestTrip.salaryPerPerson;
            recentTrips = allTrips.take(3).toList();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // MAIN SUMMARY CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Recent Trip Owner Share",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "${fmt.format(recentOwnerShare)} LKR",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          "Salary / Person: ${fmt.format(recentSalary)} LKR",
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // QUICK ACTIONS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildActionButton("New Trip", Icons.add, Colors.blue,
                        () => onNavigate(1)),
                    const SizedBox(width: 15),
                    _buildActionButton("History", Icons.history, Colors.orange,
                        () => onNavigate(2)),
                    const SizedBox(width: 15),
                    _buildActionButton("Analysis", Icons.bar_chart,
                        Colors.purple, () => onNavigate(3)),
                  ],
                ),

                const SizedBox(height: 30),

                // RECENT ACTIVITY
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Recent Activity (Last 3)",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 15),

                recentTrips.isEmpty
                    ? _buildEmptyState()
                    : Column(
                        children: recentTrips
                            .map((trip) => _buildRecentTripCard(trip))
                            .toList(),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 10),
              Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentTripCard(TripData trip) {
    final date = DateTime.parse(trip.date);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.calendar_today, color: Colors.green),
        ),
        title: Text(
          DateFormat('MMM dd, yyyy').format(date),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Owner Share: ${fmt.format(trip.crewShare)} LKR"),
          ],
        ),
        trailing:
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: () => onNavigate(2),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(30),
      alignment: Alignment.center,
      child: const Text("No trips recorded yet.",
          style: TextStyle(color: Colors.grey)),
    );
  }
}

// ================= TAB 2: ENTRY SCREEN =================

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  final _incomeController = TextEditingController();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();

  final List<Map<String, dynamic>> _expenseItems = [];
  final NumberFormat fmt = NumberFormat('#,##0.00');

  double _totalExpenses = 0.0;
  bool _calculated = false;
  double? _netProfit, _halfShare, _salary;

  void _addExpense() {
    if (_nameController.text.isNotEmpty && _amountController.text.isNotEmpty) {
      setState(() {
        _expenseItems.add({
          'name': _nameController.text,
          'amount': double.parse(_amountController.text),
        });
        _nameController.clear();
        _amountController.clear();
        _calculateTotals();
        _calculated = false;
      });
    }
  }

  void _editExpense(int index) {
    _nameController.text = _expenseItems[index]['name'];
    _amountController.text = _expenseItems[index]['amount'].toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Expense"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Item Name")),
            TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Cost")),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () {
                _nameController.clear();
                _amountController.clear();
                Navigator.pop(context);
              },
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.isNotEmpty &&
                  _amountController.text.isNotEmpty) {
                setState(() {
                  _expenseItems[index] = {
                    'name': _nameController.text,
                    'amount': double.parse(_amountController.text)
                  };
                  _calculateTotals();
                  _calculated = false;
                });
                _nameController.clear();
                _amountController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  void _removeExpense(int index) {
    setState(() {
      _expenseItems.removeAt(index);
      _calculateTotals();
      _calculated = false;
    });
  }

  void _calculateTotals() {
    double total = 0;
    for (var item in _expenseItems) {
      total += item['amount'];
    }
    _totalExpenses = total;
  }

  void _calculateFinal() {
    double income = double.tryParse(_incomeController.text) ?? 0.0;
    setState(() {
      _netProfit = income - _totalExpenses;
      _halfShare = _netProfit! / 2;
      _salary = _halfShare! / 5;
      _calculated = true;
    });
  }

  Future<void> _saveTrip() async {
    if (!_calculated) return;
    final trip = TripData(
      date: DateTime.now().toIso8601String(),
      income: double.parse(_incomeController.text),
      totalExpenses: _totalExpenses,
      netProfit: _netProfit!,
      crewShare: _halfShare!,
      salaryPerPerson: _salary!,
      expenseItemsJson: jsonEncode(_expenseItems),
    );
    await DatabaseHelper.instance.createTrip(trip);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip Saved Successfully!')));
      _clearAll();
    }
  }

  void _clearAll() {
    setState(() {
      _incomeController.clear();
      _expenseItems.clear();
      _totalExpenses = 0;
      _calculated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("New Trip Entry")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _incomeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: "Total Income",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money, color: Colors.green)),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                    child: TextField(
                        controller: _nameController,
                        decoration:
                            const InputDecoration(labelText: "Expense Name"))),
                const SizedBox(width: 10),
                Expanded(
                    child: TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: "Cost"))),
                IconButton(
                    icon: const Icon(Icons.add_circle,
                        size: 30, color: Colors.blue),
                    onPressed: _addExpense)
              ],
            ),
            if (_expenseItems.isNotEmpty)
              Container(
                height: 200,
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8)),
                child: ListView.separated(
                  separatorBuilder: (ctx, i) => const Divider(height: 1),
                  itemCount: _expenseItems.length,
                  itemBuilder: (ctx, i) => ListTile(
                    dense: true,
                    title: Text(_expenseItems[i]['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("- ${fmt.format(_expenseItems[i]['amount'])}",
                            style: const TextStyle(color: Colors.red)),
                        IconButton(
                            icon: const Icon(Icons.edit,
                                size: 18, color: Colors.blue),
                            onPressed: () => _editExpense(i)),
                        IconButton(
                            icon: const Icon(Icons.delete,
                                size: 18, color: Colors.grey),
                            onPressed: () => _removeExpense(i)),
                      ],
                    ),
                  ),
                ),
              ),
            Text("Total Expenses: ${fmt.format(_totalExpenses)}",
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    fontSize: 16)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _calculateFinal,
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50)),
              child: const Text("CALCULATE PROFIT"),
            ),
            if (_calculated) ...[
              const Divider(height: 30),
              _buildResultRow("Net Profit", _netProfit!),
              _buildResultRow("Boat Share (50%)", _halfShare!),
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200)),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Salary (Per Person)",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                      Text(fmt.format(_salary!),
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                    ]),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _saveTrip,
                icon: const Icon(Icons.save),
                label: const Text("SAVE TO DATABASE"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    padding: const EdgeInsets.all(15)),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, double val) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label),
          Text(fmt.format(val),
              style: const TextStyle(fontWeight: FontWeight.bold))
        ]));
  }
}

// ================= TAB 3: HISTORY =================

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<TripData>> _tripsFuture;
  final NumberFormat fmt = NumberFormat('#,##0');

  @override
  void initState() {
    super.initState();
    _refreshTrips();
  }

  void _refreshTrips() {
    setState(() {
      _tripsFuture = DatabaseHelper.instance.getAllTrips();
    });
  }

  Future<void> _generatePdf(TripData trip) async {
    final doc = pw.Document();
    final expenseList = jsonDecode(trip.expenseItemsJson) as List;
    final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.parse(trip.date));
    final pdfFmt = NumberFormat('#,##0.00');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    color: PdfColors.blue900,
                    child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text("VESSEL FINANCE REPORT",
                              style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontSize: 22,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text("OFFICIAL RECORD",
                              style: pw.TextStyle(
                                  color: PdfColors.white, fontSize: 14)),
                        ])),
                pw.SizedBox(height: 20),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Date: $dateStr"),
                      pw.Text("ID: #${trip.id}")
                    ]),
                pw.Divider(),
                pw.Text("Expenses",
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.TableHelper.fromTextArray(
                  // FIXED: Added 'const' here to fix the warning
                  headerDecoration:
                      const pw.BoxDecoration(color: PdfColors.grey300),
                  headers: ['Item', 'Amount'],
                  data: [
                    ...expenseList.map((e) => [
                          e['name'],
                          pdfFmt.format(double.parse(e['amount'].toString()))
                        ]),
                    ['TOTAL EXPENSES', pdfFmt.format(trip.totalExpenses)]
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Total Income:"),
                      pw.Text(pdfFmt.format(trip.income))
                    ]),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("NET PROFIT:",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(pdfFmt.format(trip.netProfit),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold))
                    ]),
                pw.Divider(),
                pw.SizedBox(height: 10),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("OWNER SHARE (50%):"),
                      pw.Text(pdfFmt.format(trip.crewShare))
                    ]),
                pw.SizedBox(height: 5),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("CREW SHARE (50%):"),
                      pw.Text(pdfFmt.format(trip.crewShare))
                    ]),
                pw.SizedBox(height: 10),
                pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    color: PdfColors.green100,
                    child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text("SALARY PER PERSON",
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text(pdfFmt.format(trip.salaryPerPerson),
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold)),
                        ])),
                pw.Spacer(),
                pw.Center(
                    child: pw.Text("Powered by Vessel Finance App",
                        style: const pw.TextStyle(
                            color: PdfColors.grey, fontSize: 10))),
              ]);
        },
      ),
    );
    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => doc.save());
  }

  void _deleteTrip(int id) async {
    await DatabaseHelper.instance.deleteTrip(id);
    _refreshTrips();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trip History"), actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshTrips)
      ]),
      body: FutureBuilder<List<TripData>>(
        future: _tripsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No trips found"));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            padding: const EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final trip = snapshot.data![index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                DateFormat('MMM dd, yyyy')
                                    .format(DateTime.parse(trip.date)),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () => _deleteTrip(trip.id!)),
                          ]),
                      const Divider(),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                "Profit: ${fmt.format(trip.netProfit)}",
                                style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold)),
                            Text(
                                "Salary: ${fmt.format(trip.salaryPerPerson)}"),
                          ]),
                      TextButton.icon(
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text("PDF Report"),
                          onPressed: () => _generatePdf(trip))
                    ])),
              );
            },
          );
        },
      ),
    );
  }
}

// ================= TAB 4: PROFESSIONAL ANALYSIS =================

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NumberFormat compactFmt = NumberFormat.compact();
    final NumberFormat currencyFmt = NumberFormat('#,##0');

    return Scaffold(
      appBar: AppBar(title: const Text("Profit Analysis")),
      body: FutureBuilder<List<TripData>>(
        future: DatabaseHelper.instance.getAllTrips(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("No data to analyze",
                  style: TextStyle(color: Colors.grey)),
            );
          }

          final allData = snapshot.data!;
          allData.sort((a, b) => a.date.compareTo(b.date));

          double totalProfit = 0;
          double maxProfit = 0;
          for (var t in allData) {
            totalProfit += t.netProfit;
            if (t.netProfit > maxProfit) maxProfit = t.netProfit;
          }
          double avgProfit = totalProfit / allData.length;

          final chartData = allData.length > 5
              ? allData.sublist(allData.length - 5)
              : allData;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildAnalysisCard("Average Profit",
                          currencyFmt.format(avgProfit), Colors.blue),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildAnalysisCard("Highest Profit",
                          currencyFmt.format(maxProfit), Colors.green),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                const Text(
                  "Profit Trend (Last 5 Trips)",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                Container(
                  height: 300,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4))
                    ],
                  ),
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => FlLine(
                            color: Colors.grey.withValues(alpha: 0.2),
                            strokeWidth: 1),
                      ),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          // FIXED: Changed getTooltipColor to tooltipBgColor
                          tooltipBgColor: Colors.blueGrey,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              "${currencyFmt.format(rod.toY)} LKR",
                              const TextStyle(color: Colors.white),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= 0 &&
                                  value.toInt() < chartData.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    DateFormat('MMM dd').format(DateTime.parse(
                                        chartData[value.toInt()].date)),
                                    style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey),
                                  ),
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              if (value == 0) return const SizedBox();
                              return Text(
                                compactFmt.format(value),
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.grey),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: chartData.asMap().entries.map((e) {
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: e.value.netProfit,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                              width: 22,
                              borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(6),
                                  topRight: Radius.circular(6)),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnalysisCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("LKR", style: TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}