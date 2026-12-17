import 'l10n/ui_text.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'services/media_cache.dart';
import 'models.dart';

part 'services/incoming_files.dart';
part 'services/file_service.dart';
part 'services/download_task_record.dart';
part 'services/error_log.dart';
part 'services/background_download.dart';
part 'services/download_tasks.dart';
part 'services/download_sources.dart';
part 'services/media_store.dart';
part 'services/voice_playback.dart';
part 'services/catalog.dart';
part 'services/characters.dart';
part 'services/projects.dart';
part 'services/settings.dart';
part 'services/storage_root.dart';
