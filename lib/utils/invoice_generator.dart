import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class InvoiceGenerator {
  static Future<String> generate({
    required int orderId,
    required String customer,
    required String dish,
    required double price,
    required String paymentMethod,
    required String date,
  }) async {
    final pdf = pw.Document();

    pw.ImageProvider? logo;
    try {
      logo = await imageFromAssetBundle('assets/logo.png');
    } catch (_) {
      logo = null;
    }

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          _buildHeader(orderId, customer, date, logo),
          pw.SizedBox(height: 20),
          _buildDetails(dish, price, paymentMethod),
          pw.SizedBox(height: 40),
          _buildFooter(),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/invoice_$orderId.pdf');
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  /// ✅ Ouvre le PDF avec l’aperçu intégré (sans app externe)
  static Future<void> openPdf(String path) async {
    final file = File(path);
    await Printing.layoutPdf(onLayout: (_) => file.readAsBytes());
  }

  // ==================== SECTIONS ====================

  static pw.Widget _buildHeader(
      int id, String client, String date, pw.ImageProvider? logo) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex("#1E1E1E"),
        borderRadius: pw.BorderRadius.circular(12),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "RestoFlow",
                style: pw.TextStyle(
                  fontSize: 26,
                  color: PdfColor.fromHex("#FF7043"),
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text("Facture #$id",
                  style: pw.TextStyle(
                    fontSize: 14,
                    color: PdfColors.white,
                  )),
              pw.Text("Client : $client",
                  style: pw.TextStyle(
                      color: PdfColor.fromInt(0xFFE0E0E0), fontSize: 12)),
              pw.Text("Date : $date",
                  style: pw.TextStyle(
                      color: PdfColor.fromInt(0xFFE0E0E0), fontSize: 12)),
            ],
          ),
          if (logo != null)
            pw.Container(
              height: 60,
              width: 60,
              decoration: pw.BoxDecoration(
                shape: pw.BoxShape.circle,
                image: pw.DecorationImage(image: logo, fit: pw.BoxFit.cover),
              ),
            ),
        ],
      ),
    );
  }

  static pw.Widget _buildDetails(String dish, double price, String method) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: PdfColor.fromHex("#FF7043"), width: 2),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text("🧾 Détails de la commande",
              style: pw.TextStyle(
                  fontSize: 16,
                  color: PdfColor.fromHex("#FF7043"),
                  fontWeight: pw.FontWeight.bold)),
          pw.Divider(color: PdfColor.fromHex("#FF7043")),
          pw.SizedBox(height: 10),
          pw.Text("Plat(s) : $dish",
              style: const pw.TextStyle(fontSize: 13, color: PdfColors.black)),
          pw.Text("Montant total : ${price.toStringAsFixed(2)} €",
              style: pw.TextStyle(
                  fontSize: 14,
                  color: PdfColor.fromHex("#FF7043"),
                  fontWeight: pw.FontWeight.bold)),
          pw.Text("Méthode de paiement : $method",
              style:
              const pw.TextStyle(color: PdfColors.black, fontSize: 13)),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Center(
      child: pw.Column(
        children: [
          pw.Divider(thickness: 1, color: PdfColors.grey400),
          pw.SizedBox(height: 10),
          pw.Text(
            "Merci pour votre confiance ! 🍽️",
            style: pw.TextStyle(
              color: PdfColor.fromHex("#FF7043"),
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            "RestoFlow © ${DateTime.now().year}",
            style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
