import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:animate_do/animate_do.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../db/order_dao.dart';
import '../db/session.dart';
import 'login_screen.dart';
import 'manage_food_screen.dart';
import 'manage_users_screen.dart';
import 'manage_reviews_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final OrderDao dao = OrderDao();
  int totalOrders = 0;
  double avgOrderValue = 0;
  String peakTime = "—";
  List<Map<String, dynamic>> orders = [];

  bool loading = true;
  Map<String, int> statusCount = {};
  Map<String, int> dateCount = {};
  Map<String, int> hourCount = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    orders = await dao.getAllOrders();
    if (orders.isEmpty) {
      setState(() => loading = false);
      return;
    }

    totalOrders = orders.length;
    double total = 0;
    Map<String, int> tempStatus = {};
    Map<String, int> tempDate = {};
    Map<String, int> tempHour = {};

    for (var order in orders) {
      total += (order['price'] ?? 0) * (order['quantity'] ?? 1);
      final status = (order['status'] ?? "Inconnue").toString();
      tempStatus[status] = (tempStatus[status] ?? 0) + 1;

      final createdAt = order['createdAt'] ?? '';
      if (createdAt.isNotEmpty) {
        final dt = DateTime.tryParse(createdAt);
        if (dt != null) {
          final dateKey =
              "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
          tempDate[dateKey] = (tempDate[dateKey] ?? 0) + 1;
          final hour = dt.hour.toString();
          tempHour[hour] = (tempHour[hour] ?? 0) + 1;
        }
      }
    }

    avgOrderValue = total / totalOrders;
    if (tempHour.isNotEmpty) {
      final top = tempHour.entries.reduce((a, b) => a.value > b.value ? a : b);
      peakTime = "${top.key}:00";
    }

    setState(() {
      loading = false;
      statusCount = tempStatus;
      dateCount = tempDate;
      hourCount = tempHour;
    });
  }

  // EXPORT CSV
  Future<void> _exportCSV() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = "${directory.path}/orders_export.csv";
    final headers = ["ID", "Plat", "Client", "Prix", "Quantité", "Statut", "Date"];
    final rows = orders.map((o) {
      return [
        o['id'],
        o['dish'],
        o['customer'],
        o['price'],
        o['quantity'],
        o['status'],
        o['createdAt']
      ];
    }).toList();

    final csvData = const ListToCsvConverter().convert([headers, ...rows]);
    final file = File(path);
    await file.writeAsString(csvData);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Fichier CSV exporté : $path"),
        backgroundColor: Colors.deepOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // EXPORT PDF (avec graphiques)
  Future<void> _exportPDF() async {
    final pdf = pw.Document();
    final fontRegular = pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Regular.ttf"));
    final fontBold = pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Bold.ttf"));

    final pieImage = await _captureChart(_PieChartPainter(statusCount));
    final lineImage = await _captureChart(_LineChartPainter(dateCount));
    final barImage = await _captureChart(_BarChartPainter(hourCount));

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        build: (context) => [
          pw.Text("RestoFlow — Rapport Administratif",
              style: pw.TextStyle(font: fontBold, fontSize: 22)),
          pw.SizedBox(height: 10),
          pw.Text("Total commandes : $totalOrders"),
          pw.Text("Moyenne commande : ${avgOrderValue.toStringAsFixed(2)} €"),
          pw.Text("Heure de pic : $peakTime"),
          pw.SizedBox(height: 20),
          if (pieImage != null)
            pw.Image(pw.MemoryImage(pieImage), height: 180),
          if (lineImage != null)
            pw.Image(pw.MemoryImage(lineImage), height: 180),
          if (barImage != null)
            pw.Image(pw.MemoryImage(barImage), height: 180),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: ["ID", "Plat", "Client", "Prix", "Qté", "Statut", "Date"],
            data: orders.map((o) {
              return [
                o['id'].toString(),
                o['dish'] ?? "",
                o['customer'] ?? "",
                o['price'].toString(),
                o['quantity'].toString(),
                o['status'] ?? "",
                o['createdAt'] ?? "",
              ];
            }).toList(),
            headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.orange),
            cellStyle: pw.TextStyle(font: fontRegular, fontSize: 9),
            border: pw.TableBorder.all(width: 0.3, color: PdfColors.grey),
          ),
        ],
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: "RestoFlow_Report.pdf");
  }

  Future<Uint8List?> _captureChart(CustomPainter painter) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    painter.paint(canvas, const Size(300, 200));
    final picture = recorder.endRecording();
    final img = await picture.toImage(600, 400);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  }

  void _showExportMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFDF8F2),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: Icon(Icons.table_chart, color: Colors.deepOrange),
                  title: Text("Exporter en CSV"),
                  onTap: () {
                    Navigator.pop(context);
                    _exportCSV();
                  },
                ),
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: Icon(Icons.picture_as_pdf, color: Colors.deepOrange),
                  title: Text("Exporter en PDF"),
                  onTap: () {
                    Navigator.pop(context);
                    _exportPDF();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F2),
      appBar: AppBar(
        title: Text(
          'Tableau de bord Admin',
          style: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFFDF8F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.deepOrange),
            onPressed: () {
              currentUserEmail = null;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
          ),
        ],
      ),
      body: loading
          ? Center(
        child: CircularProgressIndicator(color: Colors.deepOrange),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Section KPI
            _buildKpiSection(),

            const SizedBox(height: 30),

            // Section Graphiques
            _buildSectionTitle("Statistiques des commandes"),
            const SizedBox(height: 20),

            if (statusCount.isNotEmpty) ...[
              _buildPieChartWidget(),
              _buildLegend(statusCount),
              const SizedBox(height: 25),
            ],

            if (dateCount.isNotEmpty) ...[
              _buildSectionTitle("Évolution des commandes"),
              _buildLineChartWidget(),
              const SizedBox(height: 25),
            ],

            if (hourCount.isNotEmpty) ...[
              _buildSectionTitle("Commandes par heure"),
              _buildBarChartWidget(),
              const SizedBox(height: 25),
            ],

            // Section Administration
            _buildSectionTitle("Gestion"),
            const SizedBox(height: 15),
            _buildAdminButtons(context),

            const SizedBox(height: 25),

            // Bouton d'export
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "Export des données",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _exportCSV,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          icon: Icon(Icons.table_chart, size: 20),
                          label: Text('CSV'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _exportPDF,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          icon: Icon(Icons.picture_as_pdf, size: 20),
                          label: Text('PDF'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== UI WIDGETS =====================
  Widget _buildKpiSection() {
    return Row(
      children: [
        Expanded(
          child: FadeInUp(
            child: _buildKpiCard(
              Icons.shopping_bag,
              "Commandes",
              "$totalOrders",
              Colors.deepOrange,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: _buildKpiCard(
              Icons.euro,
              "Moyenne",
              "${avgOrderValue.toStringAsFixed(2)} €",
              Colors.green,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: _buildKpiCard(
              Icons.access_time,
              "Heure de pic",
              peakTime,
              Colors.blue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard(IconData icon, String title, String value, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Align(
    alignment: Alignment.centerLeft,
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    ),
  );

  Widget _buildPieChartWidget() {
    final data = statusCount.entries.toList();
    if (data.isEmpty) return _buildNoDataMessage();
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sections: data.map((entry) {
                final color = Colors.primaries[data.indexOf(entry) % Colors.primaries.length];
                return PieChartSectionData(
                  color: color,
                  value: entry.value.toDouble(),
                  title: "${entry.value}",
                  radius: 60,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
              sectionsSpace: 2,
              centerSpaceRadius: 40,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLineChartWidget() {
    if (dateCount.isEmpty) return _buildNoDataMessage();
    final entries = dateCount.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final spots = entries.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.value.toDouble()))
        .toList();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 220,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: true),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  isCurved: true,
                  color: Colors.deepOrange,
                  barWidth: 3,
                  spots: spots,
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.deepOrange.withOpacity(0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBarChartWidget() {
    if (hourCount.isEmpty) return _buildNoDataMessage();
    final entries = hourCount.entries.toList()
      ..sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(show: false),
              gridData: const FlGridData(show: false),
              barGroups: entries.map((e) {
                final color = Colors.primaries[entries.indexOf(e) % Colors.primaries.length];
                return BarChartGroupData(
                  x: int.parse(e.key),
                  barRods: [
                    BarChartRodData(
                      toY: e.value.toDouble(),
                      color: color,
                      width: 16,
                      borderRadius: BorderRadius.circular(4),
                    )
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoDataMessage() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.bar_chart, size: 50, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              "Pas assez de données",
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Map<String, int> data) {
    final entries = data.entries.toList();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: List.generate(entries.length, (i) {
        final color = Colors.primaries[i % Colors.primaries.length];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                "${entries[i].key} (${entries[i].value})",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildAdminButtons(BuildContext context) {
    return Column(
      children: [
        _buildAdminButton(
          icon: Icons.fastfood,
          label: 'Gérer les Plats',
          color: Colors.deepOrange,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ManageFoodScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildAdminButton(
          icon: Icons.people,
          label: 'Gérer les Utilisateurs',
          color: Colors.green,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ManageUsersScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildAdminButton(
          icon: Icons.reviews,
          label: 'Gérer les Avis',
          color: Colors.blue,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ManageReviewsScreen(foodId: 0, foodName: "Tous les avis")),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAdminButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: color),
        onTap: onPressed,
      ),
    );
  }
}

// ======= Peintres PDF =======
class _PieChartPainter extends CustomPainter {
  final Map<String, int> data;
  _PieChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final total = data.values.fold(0, (a, b) => a + b);
    double start = -3.14 / 2;
    final colors = Colors.primaries;
    int i = 0;
    for (final e in data.entries) {
      final sweep = (e.value / total) * 3.14 * 2;
      paint.color = colors[i % colors.length];
      canvas.drawArc(Rect.fromLTWH(0, 0, size.width, size.height),
          start, sweep, true, paint);
      start += sweep;
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LineChartPainter extends CustomPainter {
  final Map<String, int> data;
  _LineChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final paint = Paint()
      ..color = Colors.deepOrange
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final sorted = data.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    final maxValue = sorted.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final dx = size.width / (sorted.length - 1);
    final dy = size.height / (maxValue + 1);

    final path = Path();
    for (int i = 0; i < sorted.length; i++) {
      final x = i * dx;
      final y = size.height - (sorted[i].value * dy);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BarChartPainter extends CustomPainter {
  final Map<String, int> data;
  _BarChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final sorted = data.entries.toList()
      ..sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));
    final maxValue = sorted.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final barWidth = size.width / (sorted.length * 1.5);
    final colors = Colors.primaries;
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < sorted.length; i++) {
      final value = sorted[i].value.toDouble();
      final x = i * (barWidth * 1.5);
      final barHeight = (value / maxValue) * size.height;
      paint.color = colors[i % colors.length];
      canvas.drawRect(
        Rect.fromLTWH(x, size.height - barHeight, barWidth, barHeight),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}