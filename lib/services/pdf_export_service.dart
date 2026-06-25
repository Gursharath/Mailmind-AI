import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/executive_report.dart';

class PDFExportService {
  Future<void> exportReport(ExecutiveReport report) async {
    try {
      final doc = pw.Document();
      
      final font = await PdfGoogleFonts.interRegular();
      final boldFont = await PdfGoogleFonts.interBold();

      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.letter,
          margin: const pw.EdgeInsets.all(36),
          theme: pw.ThemeData.withFont(
            base: font,
            bold: boldFont,
          ),
          build: (context) {
            return [
              // Header Block
              pw.Container(
                padding: const pw.EdgeInsets.only(bottom: 12),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: PdfColors.grey400, width: 1.5),
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'MailMind AI Executive Report',
                          style: pw.TextStyle(
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blueGrey800,
                          ),
                        ),
                        pw.Text(
                          'Your AI Executive Email Assistant',
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ],
                    ),
                    pw.Text(
                      DateTime.now().toLocal().toString().substring(0, 16),
                      style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Executive Summary
              _buildSectionTitle('Executive Summary', boldFont),
              pw.Paragraph(
                text: report.executiveSummary,
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.SizedBox(height: 15),

              // Immediate Attention
              if (report.requiresImmediateAttention.isNotEmpty) ...[
                _buildSectionTitle('🔥 Requires Immediate Attention', boldFont),
                ...report.requiresImmediateAttention.map((item) => _buildListItem(item)),
                pw.SizedBox(height: 15),
              ],

              // Meetings
              if (report.meetings.isNotEmpty) ...[
                _buildSectionTitle('📅 Meetings', boldFont),
                ...report.meetings.map((item) => _buildListItem(item)),
                pw.SizedBox(height: 15),
              ],

              // Deadlines
              if (report.deadlines.isNotEmpty) ...[
                _buildSectionTitle('⏰ Deadlines', boldFont),
                ...report.deadlines.map((item) => _buildListItem(item)),
                pw.SizedBox(height: 15),
              ],

              // Tasks Assigned
              if (report.tasksAssigned.isNotEmpty) ...[
                _buildSectionTitle('✅ Tasks Assigned', boldFont),
                ...report.tasksAssigned.map((item) => _buildListItem(item)),
                pw.SizedBox(height: 15),
              ],

              // Waiting For Reply
              if (report.waitingForMyReply.isNotEmpty) ...[
                _buildSectionTitle('📨 Waiting For Reply', boldFont),
                ...report.waitingForMyReply.map((item) => _buildListItem(item)),
                pw.SizedBox(height: 15),
              ],

              // Work & Travel & Bills
              if (report.work.isNotEmpty || report.travel.isNotEmpty || report.billsAndPayments.isNotEmpty) ...[
                _buildSectionTitle('💼 Updates (Work, Travel, Bills)', boldFont),
                if (report.work.isNotEmpty) ...[
                  pw.Text('Work:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                  ...report.work.map((item) => _buildListItem(item)),
                  pw.SizedBox(height: 5),
                ],
                if (report.travel.isNotEmpty) ...[
                  pw.Text('Travel:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                  ...report.travel.map((item) => _buildListItem(item)),
                  pw.SizedBox(height: 5),
                ],
                if (report.billsAndPayments.isNotEmpty) ...[
                  pw.Text('Bills & Payments:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                  ...report.billsAndPayments.map((item) => _buildListItem(item)),
                  pw.SizedBox(height: 5),
                ],
                pw.SizedBox(height: 10),
              ],

              // Recommended Next Actions
              _buildSectionTitle('🎯 Recommended Next Actions', boldFont),
              ...report.recommendedNextActions.asMap().entries.map((entry) {
                final idx = entry.key + 1;
                final text = entry.value;
                return pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 3),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(
                        width: 16,
                        height: 16,
                        margin: const pw.EdgeInsets.only(right: 6, top: 2),
                        alignment: pw.Alignment.center,
                        decoration: const pw.BoxDecoration(
                          shape: pw.BoxShape.circle,
                          color: PdfColors.blueGrey100,
                        ),
                        child: pw.Text(
                          '$idx',
                          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey800),
                        ),
                      ),
                      pw.Expanded(
                        child: pw.Text(
                          text,
                          style: const pw.TextStyle(fontSize: 10.5),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              pw.SizedBox(height: 20),

              // Statistics Section
              _buildSectionTitle('📊 Inbox Statistics', boldFont),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                children: [
                  _buildStatsRow('Emails Scanned', report.statistics.emailsScanned.toString(), 'Important Emails', report.statistics.importantEmails.toString()),
                  _buildStatsRow('Ignored Emails', report.statistics.ignoredEmails.toString(), 'Urgent Emails', report.statistics.urgentEmails.toString()),
                  _buildStatsRow('Tasks Found', report.statistics.tasksFound.toString(), 'Meetings Found', report.statistics.meetingsFound.toString()),
                  _buildStatsRow('Deadlines Found', report.statistics.deadlinesFound.toString(), 'Average Response Urgency', report.statistics.averageResponseUrgency),
                ],
              ),
            ];
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => doc.save(),
        name: 'MailMind_Executive_Report_${DateTime.now().toIso8601String().substring(0,10)}.pdf',
      );
    } catch (e) {
      print("Error generating PDF: $e");
      rethrow;
    }
  }

  pw.Widget _buildSectionTitle(String title, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 8, bottom: 6),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.blueGrey900,
        ),
      ),
    );
  }

  pw.Widget _buildListItem(ReportItem item) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(left: 10, bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('• ', style: const pw.TextStyle(fontSize: 12)),
          pw.Expanded(
            child: pw.RichText(
              text: pw.TextSpan(
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.black),
                children: [
                  pw.TextSpan(
                    text: '${item.title}: ',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.TextSpan(text: item.description),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.TableRow _buildStatsRow(String label1, String val1, String label2, String val2) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(label1, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(val1, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(label2, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(val2, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
        ),
      ],
    );
  }
}
