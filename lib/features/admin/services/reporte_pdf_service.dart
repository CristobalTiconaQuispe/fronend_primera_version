import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../../../data/models/ticket_model.dart';

class ReportePdfService {
  Future<Uint8List> generarReporteTecnico({
    required List<TicketModel> tickets,
    required String tecnicoNombre,
    required String especialidad,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required Uint8List fondoBytes,
  }) async {
    final pdf = pw.Document();
    final fondoImage = pw.MemoryImage(fondoBytes);

    final resueltos = tickets.where((t) => t.estadoNombre == 'Resuelto').length;
    final enProgreso = tickets.where((t) => t.estadoNombre == 'En Progreso').length;
    final pendientes = tickets.where((t) => t.estadoNombre == 'Pendiente').length;

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.letter,
          margin: pw.EdgeInsets.all(0),
          buildBackground: (context) => pw.Image(
            fondoImage,
            fit: pw.BoxFit.cover,
          ),
        ),
        header: (context) => pw.SizedBox(height: 95),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 8),
          child: pw.Text(
            'Mesa de Ayuda - Generado el ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          pw.Padding(
            padding: const pw.EdgeInsets.only(
              left: 32, right: 32, bottom: 32,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(height: 8),
                _detailRow('Técnico:', tecnicoNombre),
                _detailRow('Especialidad:', especialidad),
                _detailRow(
                  'Período:',
                  '${DateFormat('dd/MM/yyyy').format(fechaInicio)} - ${DateFormat('dd/MM/yyyy').format(fechaFin)}',
                ),
                pw.SizedBox(height: 16),
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Resumen',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      _summaryRow('Total atendidos:', '${tickets.length}', PdfColors.blue800),
                      _summaryRow('Resueltos:', '$resueltos', PdfColors.green700),
                      _summaryRow('En Progreso:', '$enProgreso', PdfColors.orange700),
                      _summaryRow('Pendientes:', '$pendientes', PdfColors.red700),
                    ],
                  ),
                ),
                pw.SizedBox(height: 16),
                if (tickets.isEmpty)
                  pw.Center(
                    child: pw.Text(
                      'No hay tickets en este período.',
                      style: pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
                    ),
                  )
                else ...[
                  pw.Text(
                    'Detalle de Tickets',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Table(
                    border: pw.TableBorder.all(
                      color: PdfColors.grey300,
                      width: 0.5,
                    ),
                    columnWidths: {
                      0: const pw.FlexColumnWidth(0.5),
                      1: const pw.FlexColumnWidth(1.3),
                      2: const pw.FlexColumnWidth(1.6),
                      3: const pw.FlexColumnWidth(1.6),
                      4: const pw.FlexColumnWidth(2.5),
                      5: const pw.FlexColumnWidth(1.1),
                      6: const pw.FlexColumnWidth(0.9),
                    },
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                        children: [
                          _headerCell('Nr'),
                          _headerCell('Fecha atención'),
                          _headerCell('Usuario'),
                          _headerCell('Problema'),
                          _headerCell('Descripción'),
                          _headerCell('Fecha creación'),
                          _headerCell('Estado'),
                        ],
                      ),
                      ...tickets.asMap().entries.map(
                        (entry) {
                          final i = entry.key + 1;
                          final t = entry.value;
                          return pw.TableRow(
                            children: [
                              _cell(i.toString()),
                              _cell(DateFormat('dd/MM/yy HH:mm').format(t.updatedAt)),
                              _cell(t.usuarioNombre ?? '---'),
                              _cell(t.tipoProblemaNombre ?? '---'),
                              _cell(_truncate(t.descripcion, 50)),
                              _cell(DateFormat('dd/MM/yy HH:mm').format(t.createdAt)),
                              _cell(t.estadoNombre),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 40),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                    children: [
                      pw.Column(
                        children: [
                          pw.Text(
                            '____________________________',
                            style: pw.TextStyle(fontSize: 10),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Firma del Técnico',
                            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                          ),
                        ],
                      ),
                      pw.Column(
                        children: [
                          pw.Text(
                            '____________________________',
                            style: pw.TextStyle(fontSize: 10),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Firma de la Institución',
                            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return await pdf.save();
  }

  String _truncate(String text, int maxLen) {
    if (text.length <= maxLen) return text;
    return '${text.substring(0, maxLen)}...';
  }

  pw.Widget _detailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 100,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Text(value, style: pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  pw.Widget _summaryRow(String label, String value, PdfColor color) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(label, style: pw.TextStyle(fontSize: 10)),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _headerCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.blue800,
        ),
      ),
    );
  }

  pw.Widget _cell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 8),
      ),
    );
  }
}
