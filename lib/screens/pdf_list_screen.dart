import 'dart:io';
import 'package:flutter/material.dart';
import '../models/pdf_model.dart';
import '../services/api_service.dart';
import '../services/db_service.dart';
import '../services/file_service.dart';
import 'pdf_viewer_screen.dart';

class PdfListScreen extends StatefulWidget {
  @override
  _PdfListScreenState createState() => _PdfListScreenState();
}

class _PdfListScreenState extends State<PdfListScreen> {
  List<PdfModel> pdfs = [];
  bool isLoading = true;
  Map<String, double> downloadProgress = {};

  @override
  void initState() {
    super.initState();
    loadPdfs();
  }

  Future<void> loadPdfs() async {
    // ابتدا داده‌ها را از API می‌گیریم
    final apiPdfs = await ApiService.fetchPdfs();

    for (var pdf in apiPdfs) {
      await DBService.insertPdf(pdf);
    }

    // حالا از دیتابیس می‌خوانیم
    final dbPdfs = await DBService.getAllPdfs();

    // بررسی وجود فایل در مسیر لوکال
    for (var pdf in dbPdfs) {
      if (pdf.localPath != null) {
        final file = File(pdf.localPath!);
        if (!file.existsSync()) {
          // فایل پاک شده، پس localPath را null کنیم
          await DBService.updatePdf(pdf.copyWith(localPath: null));
        }
      }
    }

    setState(() {
      pdfs = dbPdfs;
      isLoading = false;
    });
  }

  Future<void> downloadAndOpen(PdfModel pdf) async {
    if (pdf.localPath != null) {
      // اگر فایل موجود است، بازش کن
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PdfViewerScreen(pdf: pdf)),
      );
      return;
    }

    setState(() {
      downloadProgress[pdf.url] = 0.0;
    });

    try {
      final path = await FileService.downloadPdf(
        pdf.url,
        '${pdf.title}.pdf',
        onProgress: (received, total) {
          if (total != -1) {
            setState(() {
              downloadProgress[pdf.url] = received / total;
            });
          }
        },
      );

      final updatedPdf = PdfModel(
        id: pdf.id,
        title: pdf.title,
        url: pdf.url,
        localPath: path,
        lastPage: pdf.lastPage,
      );
      await DBService.updatePdf(updatedPdf);

      setState(() {
        downloadProgress.remove(pdf.url);
        pdfs[pdfs.indexWhere((p) => p.id == pdf.id)] = updatedPdf;
      });

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PdfViewerScreen(pdf: updatedPdf)),
      );
    } catch (e) {
      setState(() {
        downloadProgress.remove(pdf.url);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطا در دانلود')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('PDF List')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: pdfs.length,
              itemBuilder: (context, index) {
                final pdf = pdfs[index];
                final isDownloading = downloadProgress.containsKey(pdf.url);
                return ListTile(
                  title: Text(pdf.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pdf.localPath != null
                            ? 'دانلود شده (آفلاین)'
                            : 'آنلاین',
                      ),
                      if (isDownloading) ...[
                        LinearProgressIndicator(
                          value: downloadProgress[pdf.url],
                          minHeight: 4,
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${(downloadProgress[pdf.url]! * 100).toStringAsFixed(0)}%',
                        ),
                      ],
                      if (pdf.lastPage != null)
                        Text('آخرین صفحه: ${pdf.lastPage}'),
                    ],
                  ),
                  trailing: isDownloading
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            value: downloadProgress[pdf.url],
                            strokeWidth: 2,
                          ),
                        )
                      : (pdf.localPath != null
                            ? Icon(Icons.visibility, color: Colors.green)
                            : Icon(Icons.download)),
                  onTap: () => downloadAndOpen(pdf),
                );
              },
            ),
    );
  }
}
