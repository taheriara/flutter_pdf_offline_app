import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import '../models/pdf_model.dart';
import '../services/db_service.dart';

class PdfViewerScreen extends StatefulWidget {
  final PdfModel pdf;

  PdfViewerScreen({required this.pdf});

  @override
  _PdfViewerScreenState createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('PDF Viewer'),
        actions: [
          IconButton(
            icon: Icon(Icons.bookmark),
            onPressed: () async {
              await DBService.updatePdf(
                widget.pdf.copyWith(lastPage: currentPage),
              );
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('صفحه نشان‌گذاری شد')));
            },
          ),
        ],
      ),
      body: PDFView(
        filePath: widget.pdf.localPath,
        defaultPage: widget.pdf.lastPage ?? 0,
        onPageChanged: (page, total) {
          currentPage = page ?? 0;
        },
      ),
    );
  }

  @override
  void dispose() {
    DBService.updatePdf(widget.pdf.copyWith(lastPage: currentPage));
    super.dispose();
  }
}
