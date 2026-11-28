import UserNotifications

/// Rich pushes: downloads the image a campaign / order push carries (FCM puts
/// it in `fcm_options.image`; the server sets `mutable-content: 1` whenever
/// there is one) and attaches it, so iOS shows it in the banner and the
/// expanded notification. Anything that goes wrong delivers the push as is.
class NotificationService: UNNotificationServiceExtension {
  private var contentHandler: ((UNNotificationContent) -> Void)?
  private var bestAttempt: UNMutableNotificationContent?
  private var task: URLSessionDownloadTask?

  override func didReceive(
    _ request: UNNotificationRequest,
    withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void
  ) {
    self.contentHandler = contentHandler
    let content = (request.content.mutableCopy() as? UNMutableNotificationContent)
    bestAttempt = content

    guard let content = content, let url = Self.imageURL(in: request.content.userInfo) else {
      contentHandler(request.content)
      return
    }

    task = URLSession.shared.downloadTask(with: url) { [weak self] location, response, _ in
      defer { self?.deliver() }
      guard let location = location else { return }
      let ext = Self.fileExtension(for: response, url: url)
      let target = URL(fileURLWithPath: NSTemporaryDirectory())
        .appendingPathComponent(UUID().uuidString)
        .appendingPathExtension(ext)
      do {
        try FileManager.default.moveItem(at: location, to: target)
        let attachment = try UNNotificationAttachment(identifier: "image", url: target)
        content.attachments = [attachment]
      } catch {
        // Unsupported or broken image: the text-only push still goes out.
      }
    }
    task?.resume()
  }

  /// Called just before the extension's time runs out: deliver what we have.
  override func serviceExtensionTimeWillExpire() {
    task?.cancel()
    deliver()
  }

  private func deliver() {
    guard let handler = contentHandler else { return }
    contentHandler = nil
    if let content = bestAttempt {
      handler(content)
    }
  }

  /// `fcm_options.image` (FCM), else a plain `image` data key.
  static func imageURL(in userInfo: [AnyHashable: Any]) -> URL? {
    let fcm = userInfo["fcm_options"] as? [String: Any]
    let raw = (fcm?["image"] as? String) ?? (userInfo["image"] as? String)
    guard let string = raw, let url = URL(string: string),
          let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http"
    else { return nil }
    return url
  }

  /// iOS picks the attachment type from the file extension.
  static func fileExtension(for response: URLResponse?, url: URL) -> String {
    switch response?.mimeType?.lowercased() {
    case "image/png": return "png"
    case "image/gif": return "gif"
    case "image/webp": return "webp"
    case "image/heic": return "heic"
    case "image/jpeg", "image/jpg": return "jpg"
    default:
      let ext = url.pathExtension.lowercased()
      return ext.isEmpty ? "jpg" : ext
    }
  }
}
