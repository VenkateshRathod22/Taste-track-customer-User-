class PrescriptionFile {
  const PrescriptionFile({
    required this.id,
    required this.fileUrl,
    this.path,
    this.mimeType,
  });

  factory PrescriptionFile.fromJson(Map<String, dynamic> json) {
    return PrescriptionFile(
      id: json['id'] as int,
      fileUrl: json['file_url'] as String? ?? '',
      path: json['path'] as String?,
      mimeType: json['mime_type'] as String?,
    );
  }

  final int id;

  /// Short-lived signed URL — for showing the file only.
  final String fileUrl;

  /// The stable stored path, if private.
  final String? path;
  final String? mimeType;

  bool get isPdf =>
      mimeType == 'application/pdf' ||
      fileUrl.toLowerCase().split('?').first.endsWith('.pdf');
}
