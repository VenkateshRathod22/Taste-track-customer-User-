import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a phone dialer or mail client, toasting [failureMessage] if the
/// device has nothing that can handle it (common on simulators).
Future<void> launchContact(Uri uri, {required String failureMessage}) async {
  var opened = false;
  try {
    opened = await launchUrl(uri);
  } catch (_) {}
  if (!opened) {
    RapidToast.error(failureMessage);
  }
}

Uri telUri(String phone) =>
    Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), ''));

Uri mailUri(String email, {String? subject}) => Uri(
      scheme: 'mailto',
      path: email,
      query: subject == null ? null : 'subject=${Uri.encodeComponent(subject)}',
    );

/// A WhatsApp chat with [phone] (international format), optionally with a
/// prefilled [text]. Opens the app when installed, else WhatsApp Web.
Uri whatsappUri(String phone, {String? text}) => Uri(
      scheme: 'https',
      host: 'wa.me',
      path: phone.replaceAll(RegExp(r'[^\d]'), ''),
      queryParameters: text == null ? null : {'text': text},
    );
