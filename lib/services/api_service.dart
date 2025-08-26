import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pdf_model.dart';

class ApiService {
  /// اگر API واقعی دارید این آدرس را تنظیم کنید
  final String baseUrl = 'https://example.com/api/audios';

  /// اگر هنوز API آماده نیست، Mock را فعال کنید
  final bool useMock = true;

  static Future<List<PdfModel>> fetchPdfs() async {
    if (true) {
      //useMock
      // نمونهٔ ساده – آدرس‌ها باید مستقیم قابل دانلود باشند
      await Future.delayed(const Duration(milliseconds: 500));
      final mockJson = [
        {
          'id': 1,
          'title': 'Sample 1',
          'url': 'https://almiqat.com/dl/books/tajvid4_00.pdf',
        },
        {
          'id': 2,
          'title': 'Sample 2',
          'url': 'https://almiqat.com/dl/books/tajvid4_01.pdf',
        },
        {
          'id': 3,
          'title': 'Sample 3',
          'url': 'https://almiqat.com/dl/books/tajvid4_02.pdf',
        },
      ];
      return mockJson.map((e) => PdfModel.fromMap(e)).toList();
    }

    // final response = await http.get(Uri.parse(baseUrl));

    // // final response = await http.get(Uri.parse('https://example.com/api/pdfs'));
    // if (response.statusCode == 200) {
    //   final List<dynamic> data = json.decode(response.body);
    //   return data
    //       .map((e) => PdfModel(title: e['title'], url: e['url']))
    //       .toList();
    // } else {
    //   throw Exception('Failed to load PDFs');
    // }
  }
}
