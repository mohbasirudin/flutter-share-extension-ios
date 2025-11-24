import 'dart:math' as math;
import 'dart:io';
import 'dart:typed_data';
import 'package:mime/mime.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class FileInfo {
  final String path;
  final String uri;
  final String name;
  final String type;
  final int sizeBytes;
  final String sizeLabel;
  final Uint8List? thumbnailBytes; // <--- changed
  final Duration? duration;

  FileInfo({
    required this.path,
    required this.uri,
    required this.name,
    required this.type,
    required this.sizeBytes,
    required this.sizeLabel,
    this.thumbnailBytes,
    this.duration,
  });
}

Future<FileInfo> getFileInfo(String filePath) async {
  try {
    final file = File(filePath);
    final name = file.uri.pathSegments.last;
    final uri = file.uri.toString();
    final sizeBytes = await file.length();
    final type = detectMimeType(filePath);

    String sizeFormatted = formatBytes(sizeBytes);
    Uint8List? thumbBytes;
    Duration? videoDuration;

    // ---- IMAGE ----
    if (type == "image") {
      thumbBytes = await file.readAsBytes(); // image already ok
    }

    // ---- VIDEO ----
    if (type == "video") {
      thumbBytes = await VideoThumbnail.thumbnailData(
        video: filePath,
        imageFormat: ImageFormat.PNG,
        maxHeight: 512,
        quality: 75,
      );

      if (thumbBytes == null) {
        print("FAILED to generate thumbnail for $filePath");
      }

      // duration
      final controller = VideoPlayerController.file(file);
      await controller.initialize();
      videoDuration = controller.value.duration;
      await controller.dispose();
    }

    return FileInfo(
      path: filePath,
      uri: uri,
      name: name,
      type: type,
      sizeBytes: sizeBytes,
      sizeLabel: sizeFormatted,
      thumbnailBytes: thumbBytes,
      duration: videoDuration,
    );
  } catch (e) {
    print("getFileInfo error: $e");
    return FileInfo(
      path: filePath,
      uri: "",
      name: "",
      type: "",
      sizeBytes: 0,
      sizeLabel: "",
    );
  }
}

String detectMimeType(String path) {
  final mime = lookupMimeType(path) ?? "";

  if (mime.startsWith("image/")) return "image";
  if (mime.startsWith("video/")) return "video";
  if (mime.startsWith("audio/")) return "audio";
  if (mime == "application/pdf") return "pdf";
  if (mime.startsWith("text/")) return "text";

  return "file";
}

String formatBytes(int bytes, [int decimals = 2]) {
  if (bytes <= 0) return "0 B";
  const suffixes = ["B", "KB", "MB", "GB", "TB"];
  final i = (bytes != 0) ? (math.log(bytes) / math.log(1024)).floor() : 0;
  final size = (bytes / math.pow(1024, i)).toStringAsFixed(decimals);
  return "$size ${suffixes[i]}";
}
