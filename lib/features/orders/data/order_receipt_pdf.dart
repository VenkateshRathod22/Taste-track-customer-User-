import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../core/config/api_config.dart';
import 'order_history_repository.dart';

/// The order's receipt as a PDF the customer can save or send.
///
/// The backend renders the receipt page (`GET /api/orders/{id}/receipt`, in
/// the app language and the order's own currency); the device's web engine
/// prints it to PDF, so Arabic/Urdu shaping and RTL come out right without
/// bundling fonts. The platform share sheet then offers Save to Files, mail,
/// chat apps and so on.
class OrderReceiptPdf {
  OrderReceiptPdf({OrderHistoryRepository? repository})
      : _orders = repository ?? OrderHistoryRepository();

  final OrderHistoryRepository _orders;

  Future<Uint8List> build(int orderId) async {
    final html = await _orders.fetchReceiptHtml(orderId);
    // Deprecated upstream in favour of building PDFs with package:pdf
    // widgets, but those can't shape Devanagari or Nastaliq (hi / ur) — the
    // platform web engine can. Revisit if printing ever drops it.
    // ignore: deprecated_member_use
    return Printing.convertHtml(
      html: html,
      baseUrl: ApiConfig.baseUrl,
      format: PdfPageFormat.a4,
    );
  }

  /// Builds and opens the share sheet. Throws on network / render failure.
  Future<void> share(
      {required int orderId, required String orderNumber}) async {
    final bytes = await build(orderId);
    await Printing.sharePdf(bytes: bytes, filename: fileName(orderNumber));
  }

  /// `receipt-RM-1234.pdf` — safe for every file system.
  static String fileName(String orderNumber) {
    final safe = orderNumber.replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '-');
    return 'receipt-${safe.isEmpty ? 'order' : safe}.pdf';
  }
}
