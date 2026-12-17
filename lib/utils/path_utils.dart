import 'dart:io' show Platform, Process;

import 'package:url_launcher/url_launcher.dart' show launchUrl;

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:path/path.dart' as path;

late final String tmpDirPath;

late final String appSupportDirPath;

late String downloadPath;

String get defDownloadPath =>
    path.join(appSupportDirPath, PathUtils.downloadDir);

abstract final class PathUtils {
  static const videoNameType1 = '0.mp4';
  static const _fileExt = '.m4s';
  static const audioNameType2 = 'audio$_fileExt';
  static const videoNameType2 = 'video$_fileExt';
  static const coverName = 'cover.jpg';
  static const danmakuName = 'danmaku.pb';
  static const downloadDir = 'download';
  static const subtitleDir = 'subtitles';
  static const subtitleExt = '.subtitle';

  static String buildShadersAbsolutePath(
    String baseDirectory,
    List<String> shaders,
  ) {
    return shaders
        .map((shader) => path.join(baseDirectory, shader))
        .join(Platform.isWindows ? ';' : ':');
  }

  static Future<void> openDir(String dirPath) async {
    try {
      if (Platform.isWindows) {
        await Process.run('explorer', [dirPath]);
        return;
      }
      if (Platform.isMacOS) {
        await Process.run('open', [dirPath]);
        return;
      }
      if (Platform.isLinux) {
        await Process.run('xdg-open', [dirPath]);
        return;
      }
      if (Platform.isAndroid) {
        // Android 没有通用的目录打开命令行，交给系统文件管理器处理；
        // 无法拉起时给出明确提示，而不是抛 UnimplementedError。
        final uri = Uri.parse(
          'content://com.android.externalstorage.documents/document/primary:'
          '${Uri.encodeComponent(dirPath.replaceFirst(RegExp(r'^/+|/+$'), ''))}',
        );
        final ok = await launchUrl(uri);
        if (!ok) SmartDialog.showToast('请在文件管理器中查看：$dirPath');
        return;
      }
      if (Platform.isIOS) {
        final ok = await launchUrl(
          Uri.parse('shareddocuments://$dirPath'),
        );
        if (!ok) SmartDialog.showToast('请在「文件」App 中查看：$dirPath');
        return;
      }
      SmartDialog.showToast('当前平台暂不支持打开目录');
    } catch (e) {
      SmartDialog.showToast('无法打开目录：$e');
    }
  }
}
