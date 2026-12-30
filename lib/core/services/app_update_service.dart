import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../utils/logger.dart';

enum UpdateStatus { idle, downloading, readyToInstall, installing, failed }

class UpdateDownloadState {
  final UpdateStatus status;
  final double progress;
  final int bytesReceived;
  final int totalBytes;
  final String? localApkPath;
  final String? errorMessage;

  const UpdateDownloadState({
    this.status = UpdateStatus.idle,
    this.progress = 0.0,
    this.bytesReceived = 0,
    this.totalBytes = 0,
    this.localApkPath,
    this.errorMessage,
  });

  bool get isDownloading => status == UpdateStatus.downloading;
  bool get isReady => status == UpdateStatus.readyToInstall;
  bool get isFailed => status == UpdateStatus.failed;
  String get receivedMb => (bytesReceived / (1024 * 1024)).toStringAsFixed(1);
  String get totalMb => totalBytes > 0
      ? (totalBytes / (1024 * 1024)).toStringAsFixed(1)
      : '0.0';
  int get percent => (progress * 100).clamp(0, 100).toInt();

  UpdateDownloadState copyWith({
    UpdateStatus? status,
    double? progress,
    int? bytesReceived,
    int? totalBytes,
    String? localApkPath,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return UpdateDownloadState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      bytesReceived: bytesReceived ?? this.bytesReceived,
      totalBytes: totalBytes ?? this.totalBytes,
      localApkPath: localApkPath ?? this.localApkPath,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AppUpdateInfo {
  final String latestVersion;
  final int latestBuildNumber;
  final String currentVersion;
  final int currentBuildNumber;
  final String title;
  final String changelog;
  final String releaseUrl;
  final String? apkDownloadUrl;
  final String? apkSha256DownloadUrl;
  final String? desktopDownloadUrl;
  final bool hasUpdate;

  const AppUpdateInfo({
    required this.latestVersion,
    required this.latestBuildNumber,
    required this.currentVersion,
    required this.currentBuildNumber,
    required this.title,
    required this.changelog,
    required this.releaseUrl,
    this.apkDownloadUrl,
    this.apkSha256DownloadUrl,
    this.desktopDownloadUrl,
    required this.hasUpdate,
  });

  String get versionTransition =>
      'v$currentVersion (+$currentBuildNumber) → v$latestVersion (+$latestBuildNumber)';

  @override
  String toString() =>
      'AppUpdateInfo(hasUpdate: $hasUpdate, current: $currentVersion+$currentBuildNumber, latest: $latestVersion+$latestBuildNumber)';
}

/// Update checking, downloading, and installation are disabled for ZHR Music.
/// Public models and methods are retained for compatibility with existing callers.
class AppUpdateService {
  // Keep the original constructor signature for compatibility.
  AppUpdateService({
    http.Client? client,
    Dio? dio,
    String apiUrl =
        'https://api.github.com/repos/Jeswanth-009/Prism-Music/releases?per_page=5',
  });

  String? _dismissedVersion;
  String? _lastCheckError;

  String? get lastCheckError => _lastCheckError;

  final ValueNotifier<UpdateDownloadState> downloadState =
      ValueNotifier(const UpdateDownloadState());
  final ValueNotifier<AppUpdateInfo?> latestUpdate = ValueNotifier(null);

  static AppUpdateService? _instance;
  static AppUpdateService get instance => _instance ??= AppUpdateService();

  void dismissVersion(String version) {
    _dismissedVersion = version;
    if (latestUpdate.value?.latestVersion == version) {
      latestUpdate.value = null;
    }
  }

  void onAppResumedAfterInstall() {
    if (downloadState.value.status == UpdateStatus.installing) {
      downloadState.value = downloadState.value.copyWith(
        status: UpdateStatus.readyToInstall,
        clearErrorMessage: true,
      );
    }
  }

  bool isDismissed(String version) => _dismissedVersion == version;

  Future<String> getDevicePrimaryAbi({
    DeviceInfoPlugin? deviceInfoOverride,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return 'universal';
    try {
      final plugin = deviceInfoOverride ?? DeviceInfoPlugin();
      final androidInfo = await plugin.androidInfo;
      final supportedAbis = androidInfo.supportedAbis;
      for (final abi in supportedAbis) {
        final lower = abi.toLowerCase();
        if (lower.contains('arm64')) return 'arm64-v8a';
        if (lower.contains('v7') || lower.contains('armeabi')) {
          return 'armeabi-v7a';
        }
        if (lower.contains('x86_64')) return 'x86_64';
      }
      return supportedAbis.isNotEmpty ? supportedAbis.first : 'universal';
    } catch (e) {
      logDebug('AppUpdateService: Error detecting device ABI: $e');
      return 'universal';
    }
  }

  Future<AppUpdateInfo?> checkForUpdate({
    bool force = false,
    PackageInfo? overridePackageInfo,
    String? overrideDeviceAbi,
  }) async {
    _lastCheckError = null;
    latestUpdate.value = null;
    return null;
  }

  Future<void> startDownload(AppUpdateInfo info) async {
    downloadState.value = const UpdateDownloadState();
  }

  void cancelDownload() {
    downloadState.value = const UpdateDownloadState(status: UpdateStatus.idle);
  }

  Future<bool> installDownloadedApk(String filePath) async {
    downloadState.value = const UpdateDownloadState();
    return false;
  }
}
