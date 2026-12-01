import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

abstract interface class ImageSharer {
  /// [origin] ancora o painel de compartilhamento em tablets.
  Future<bool> sharePng(Uint8List bytes, String fileName, {Rect? origin});
}

class SystemImageSharer implements ImageSharer {
  const SystemImageSharer();

  @override
  Future<bool> sharePng(
    Uint8List bytes,
    String fileName, {
    Rect? origin,
  }) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'image/png')],
          fileNameOverrides: [fileName],
          sharePositionOrigin: origin,
        ),
      );
      return true;
    } on Exception {
      return false;
    }
  }
}
