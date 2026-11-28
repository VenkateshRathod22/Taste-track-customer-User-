/// What covers the prescription-only items of a pharmacy order
/// (docs/PRESCRIPTIONS.md): prescriptions the customer picked, photos
/// uploaded at checkout (stable private paths), or the pharmacy quote the
/// order is placed from.
class PrescriptionCover {
  const PrescriptionCover({
    this.prescriptionIds = const [],
    this.files = const [],
    this.patientId,
    this.quoteId,
  });

  final List<int> prescriptionIds;
  final List<({String path, String? mimeType})> files;
  final int? patientId;
  final int? quoteId;

  bool get isEmpty =>
      prescriptionIds.isEmpty && files.isEmpty && quoteId == null;

  Map<String, dynamic> toJson() => {
        if (prescriptionIds.isNotEmpty) 'prescription_ids': prescriptionIds,
        if (files.isNotEmpty)
          'prescription_files': [
            for (final file in files)
              {
                'path': file.path,
                if (file.mimeType != null) 'mime_type': file.mimeType,
              },
          ],
        if (patientId != null && files.isNotEmpty)
          'prescription_patient_id': patientId,
        if (quoteId != null) 'prescription_quote_id': quoteId,
      };
}
