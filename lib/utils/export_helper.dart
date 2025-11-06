import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import 'dart:io';

/// Export Helper class
/// Handles CSV and PDF export functionality
class ExportHelper {
  /// Export transactions to CSV
  static Future<String> exportToCSV(List<Transaction> transactions) async {
    final csvData = <List<dynamic>>[
      [
        'ID',
        'Customer Name',
        'Operation Type',
        'Gold Amount (g)',
        'Gold Type',
        'Price per Gram',
        'Total Amount',
        'Date',
      ],
    ];

    for (var transaction in transactions) {
      csvData.add([
        transaction.id,
        transaction.customerName,
        transaction.operationType,
        transaction.goldAmount,
        transaction.goldType,
        transaction.pricePerGram,
        transaction.totalAmount,
        DateFormat('yyyy-MM-dd HH:mm:ss').format(transaction.date),
      ]);
    }

    const converter = ListToCsvConverter();
    return converter.convert(csvData);
  }

  /// Export transactions to PDF
  static Future<void> exportToPDF(List<Transaction> transactions) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                'GoldLedger - Transactions Report',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColor.fromInt(0xFF02855d),
                  ),
                  children: [
                    _buildCell('ID', isHeader: true),
                    _buildCell('Customer', isHeader: true),
                    _buildCell('Type', isHeader: true),
                    _buildCell('Gold (g)', isHeader: true),
                    _buildCell('Karat', isHeader: true),
                    _buildCell('Price/g', isHeader: true),
                    _buildCell('Total', isHeader: true),
                    _buildCell('Date', isHeader: true),
                  ],
                ),
                ...transactions.map((transaction) {
                  return pw.TableRow(
                    children: [
                      _buildCell(transaction.id.toString()),
                      _buildCell(transaction.customerName),
                      _buildCell(transaction.operationType),
                      _buildCell(transaction.goldAmount.toStringAsFixed(2)),
                      _buildCell(transaction.goldType),
                      _buildCell(transaction.pricePerGram.toStringAsFixed(2)),
                      _buildCell(transaction.totalAmount.toStringAsFixed(2)),
                      _buildCell(
                        DateFormat('yyyy-MM-dd').format(transaction.date),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _buildCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 8,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? PdfColors.white : PdfColors.black,
        ),
      ),
    );
  }
}

