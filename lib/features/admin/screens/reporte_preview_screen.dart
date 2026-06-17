import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../shared/widgets/custom_app_bar.dart';

class ReportePreviewScreen extends StatelessWidget {
  final Uint8List pdfBytes;
  const ReportePreviewScreen({super.key, required this.pdfBytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Vista previa'),
      body: PdfPreview(
        build: (format) => Future.value(pdfBytes),
        allowPrinting: true,
        allowSharing: true,
      ),
    );
  }
}
