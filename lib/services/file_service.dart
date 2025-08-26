import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class FileService {
  static Future<String> downloadPdf(String url, String filename,
      {Function(int, int)? onProgress}) async {
    final dir = await getApplicationDocumentsDirectory();
    final filePath = '${dir.path}/$filename';
    await Dio().download(url, filePath, onReceiveProgress: onProgress);
    return filePath;
  }
}
