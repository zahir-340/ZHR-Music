
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// State of an in-app update download operation.
enum UpdateStatus {
  idle,
  downloading,
  readyToInstall,
  installing,
  failed,
}

/// Progress and status model for APK downloads.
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

  String get receivedMb =>
      (bytesReceived / (1024 * 1024)).toStringAsFixed(1);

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

/// Data model representing an app update check outcome.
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
      'v$currentVersion (+$currentBuildNumber) → '
      'v$latestVersion (+$latestBuildNumber)';

  @override
  String toString() =>
      'AppUpdateInfo(hasUpdate: $hasUpdate, '
      'current: $currentVersion+$currentBuildNumber, '
      'latest: $latestVersion+$latestBuildNumber)';
}

/// Update service disabled for ZHR Music.
///
/// This keeps the existing public API compatible with the app while
/// preventing all upstream update checks and downloads.
class AppUpdateService {
  static AppUpdateService? _instance;

  static AppUpdateService get instance =>
      _instance ??= AppUpdateService();

  AppUpdateService({
    Object? client,
    Object? dio,
    String? apiUrl,
  });

  String? get lastCheckError => null;

  final ValueNotifier<UpdateDownloadState> downloadState =
      ValueNotifier(const UpdateDownloadState());

  final ValueNotifier<AppUpdateInfo?> latestUpdate =
      ValueNotifier(null);

  void dismissVersion(String version) {
    latestUpdate.value = null;
  }

  void onAppResumedAfterInstall() {
    downloadState.value = const UpdateDownloadState();
  }

  bool isDismissed(String version) => true;

  Future<String> getDevicePrimaryAbi({
    DeviceInfoPlugin? deviceInfoOverride,
  }) async {
    return 'universal';
  }

  /// Automatic and manual update checks are disabled.
  Future<AppUpdateInfo?> checkForUpdate({
    bool force = false,
    PackageInfo? overridePackageInfo,
    String? overrideDeviceAbi,
  }) async {
    latestUpdate.value = null;
    return null;
  }

  /// APK downloads are disabled.
  Future<void> startDownload(AppUpdateInfo info) async {
    downloadState.value = const UpdateDownloadState();
  }

  void cancelDownload() {
    downloadState.value = const UpdateDownloadState();
  }

  /// APK installation through the update service is disabled.
  Future<bool> installDownloadedApk(String filePath) async {
    return false;
  }
}
