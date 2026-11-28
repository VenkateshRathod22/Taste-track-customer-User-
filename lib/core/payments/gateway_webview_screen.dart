import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Hosted-checkout container for gateways without a native Flutter SDK
/// (PayPal, MyFatoorah, Flutterwave, bKash, Mercado Pago, PayTabs, Tabby,
/// Paymob, Midtrans).
///
/// It watches for the server's return/cancel URLs and pops with a bool telling
/// the caller whether the customer completed the flow. That is only a hint —
/// the caller still asks the server to verify, because the URL a WebView lands
/// on proves nothing about whether money moved.
/// Whether [url] is the server's return (true) or cancel (false) page for
/// payment [reference] — `/payments/{reference}/return|cancel` — or neither
/// (null). Matched on the exact path, so a gateway page that merely contains
/// "/payments/" (or another payment's reference) never ends the flow.
bool? gatewayReturnOutcome(String url, String? reference) {
  final uri = Uri.tryParse(url);
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
    return null;
  }
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length < 3) return null;
  final tail = segments.sublist(segments.length - 3);
  if (tail[0] != 'payments') return null;
  if (reference != null && reference.isNotEmpty && tail[1] != reference) {
    return null;
  }
  return switch (tail[2]) {
    'return' => true,
    'cancel' => false,
    _ => null,
  };
}

class GatewayWebViewScreen extends StatefulWidget {
  const GatewayWebViewScreen({
    super.key,
    required this.title,
    required this.initialUrl,
    this.reference,
  });

  final String title;
  final String initialUrl;

  /// The payment being collected: only its own return/cancel URLs end the
  /// flow.
  final String? reference;

  @override
  State<GatewayWebViewScreen> createState() => _GatewayWebViewScreenState();
}

class _GatewayWebViewScreenState extends State<GatewayWebViewScreen> {
  late final WebViewController _controller;
  final _isLoading = ValueNotifier<bool>(true);
  bool _settled = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            _isLoading.value = true;
            // Android never asks about a form post (PayTabs posts the
            // customer back), so the return page is caught as it loads.
            final outcome = gatewayReturnOutcome(url, widget.reference);
            if (outcome != null) _finish(outcome);
          },
          onPageFinished: (_) => _isLoading.value = false,
          onNavigationRequest: (request) {
            final outcome = gatewayReturnOutcome(request.url, widget.reference);
            if (outcome == null) return NavigationDecision.navigate;
            _finish(outcome);
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));
  }

  void _finish(bool completed) {
    if (_settled || !mounted) return;
    _settled = true;
    Navigator.of(context).pop(completed);
  }

  @override
  void dispose() {
    _isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish(false);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title, style: RapidTextStyles.bodyMedium),
          leading: IconButton(
            icon: const PhosphorIcon(PhosphorIconsRegular.x),
            onPressed: () => _finish(false),
          ),
        ),
        body: Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _isLoading,
              builder: (_, loading, __) => loading
                  ? const LinearProgressIndicator(minHeight: 2)
                  : const SizedBox(height: 2),
            ),
            Expanded(child: WebViewWidget(controller: _controller)),
          ],
        ),
      ),
    );
  }
}
