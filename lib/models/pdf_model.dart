class PdfModel {
  final int? id;
  final String title;
  final String url;
  final String? localPath;
  final int? lastPage;

  const PdfModel({
    this.id,
    required this.title,
    required this.url,
    this.localPath,
    this.lastPage,
  });

  /// استفاده از sentinel برای تشخیص مقدارهای nullable
  static const _u = Object();

  PdfModel copyWith({
    int? id,
    String? title,
    String? url,
    Object? localPath = _u, // برای نال‌کردن
    int? lastPage,
  }) {
    return PdfModel(
      id: id ?? this.id,
      title: title ?? this.title,
      url: url ?? this.url,
      localPath: identical(localPath, _u)
          ? this.localPath
          : localPath as String?,
      lastPage: lastPage ?? this.lastPage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'url': url,
      'localPath': localPath,
      'lastPage': lastPage,
    };
  }

  factory PdfModel.fromMap(Map<String, dynamic> map) {
    return PdfModel(
      id: map['id'],
      title: map['title'],
      url: map['url'],
      localPath: map['localPath'],
      lastPage: map['lastPage'],
    );
  }
}
