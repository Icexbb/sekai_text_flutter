part of '../services.dart';

enum DownloadConflictPolicy { skip, replace }

enum DownloadTaskStatus {
  pending,
  queued,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}

class DownloadTaskRecord {
  DownloadTaskRecord({
    required this.id,
    required this.url,
    required this.fileName,
    this.storyLabel = '',
    required this.title,
    required this.status,
    required this.updatedAt,
    this.conflictPolicy = DownloadConflictPolicy.skip,
    this.error,
    this.progress,
  });

  final String id;
  final String url;
  final String fileName;
  final String storyLabel;
  String get displayName => FileService.downloadLabel(fileName, storyLabel);
  final String title;
  final DownloadConflictPolicy conflictPolicy;
  DownloadTaskStatus status;
  DateTime updatedAt;
  String? error;
  double? progress;

  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'fileName': fileName,
    'storyLabel': storyLabel,
    'title': title,
    'status': status.name,
    'conflictPolicy': conflictPolicy.name,
    'updatedAt': updatedAt.toIso8601String(),
    'error': error,
    'progress': progress,
  };

  factory DownloadTaskRecord.fromJson(Map<String, dynamic> json) {
    final rawStatus = '${json['status'] ?? DownloadTaskStatus.queued.name}';
    final status = DownloadTaskStatus.values.firstWhere(
      (value) => value.name == rawStatus,
      orElse: () => DownloadTaskStatus.queued,
    );
    return DownloadTaskRecord(
      id: '${json['id'] ?? DateTime.now().microsecondsSinceEpoch}',
      url: '${json['url'] ?? ''}',
      fileName: '${json['fileName'] ?? 'script.json'}',
      storyLabel: '${json['storyLabel'] ?? ''}',
      title: '${json['title'] ?? ''}',
      status: status,
      conflictPolicy: json['conflictPolicy'] == 'replace'
          ? DownloadConflictPolicy.replace
          : DownloadConflictPolicy.skip,
      updatedAt: DateTime.tryParse('${json['updatedAt']}') ?? DateTime.now(),
      error: json['error'] == null ? null : '${json['error']}',
      progress: _progressValue(json['progress']),
    );
  }

  static double? _progressValue(dynamic value) {
    if (value is! num) return null;
    return value.clamp(0, 1).toDouble();
  }
}
