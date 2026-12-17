// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get androidReadExternalFileFailed =>
      'Unable to read the external file';

  @override
  String get projectsTab => 'Projects';

  @override
  String get downloadsTab => 'Downloads';

  @override
  String get editorTab => 'Editor';

  @override
  String get settingsTab => 'Settings';

  @override
  String main1(String value1) {
    return 'Unable to initialize the application data directory. Please check the device \'s storage space and directory permissions and restart them. \n $value1';
  }

  @override
  String get appShell1 => 'Failed to save current item';

  @override
  String get appShell2 =>
      'The current translation is still in the editor. You can try to save it again, or you can export a backup of the project snapshot.';

  @override
  String get appShell3 => 'Stay with the current item';

  @override
  String get appShell4 => 'Export Snapshot';

  @override
  String get appShell5 => 'Retry Save';

  @override
  String get appShell6 => 'File does not have an editable script event';

  @override
  String appShell7(String value1) {
    return 'Failed to open script: $value1';
  }

  @override
  String appShell8(String value1) {
    return 'Opened from system file $value1';
  }

  @override
  String appShell9(String value1) {
    return 'Failed to open system file: $value1';
  }

  @override
  String appShell10(String value1) {
    return 'Copy $value1, please open the script and load the translation file';
  }

  @override
  String appShell11(String value1) {
    return 'Failed to load system translation file: $value1';
  }

  @override
  String appShell12(String value1) {
    return 'Open translation file: $value1';
  }

  @override
  String get appShell13 =>
      'Choose how to use this file with the current script.';

  @override
  String get appShell14 => 'Cancel';

  @override
  String get appShell15 => 'Load as Translation';

  @override
  String get appShell16 => 'Load as proofreading file';

  @override
  String get appShell17 =>
      'Please open the script and then load the translation or proofread the file.';

  @override
  String appShell18(String value1) {
    return 'Failed to load translation file: $value1';
  }

  @override
  String get appShell19 => 'Replace proofread reference?';

  @override
  String get appShell20 => 'Replace the current translation?';

  @override
  String appShell21(String value1) {
    return 'Current proofreading reference will be replaced with \'$value1 \'.';
  }

  @override
  String appShell22(String value1) {
    return 'The current translation will be replaced by \'$value1 \'.';
  }

  @override
  String get appShell23 => 'Go on.';

  @override
  String get appShell24 =>
      'The top level of the project file must be an object';

  @override
  String get appShell25 => 'Project file is not a sekai Text project snapshot';

  @override
  String appShell26(String value1) {
    return 'Import of item failed: $value1';
  }

  @override
  String get appShell27 => 'Covering local projects?';

  @override
  String appShell28(String value1) {
    return 'A project snapshot of \'$value1\' already exists locally. Continuing import will overwrite local translations, proofreading status and scroll position.';
  }

  @override
  String get appShell29 => 'Overwrite';

  @override
  String get appShell30 => 'Could not save the imported project';

  @override
  String appShell31(String value1) {
    return 'Imported project: $value1';
  }

  @override
  String get appShell32 => 'Cancelled Export';

  @override
  String get appShell33 => 'Project Exported';

  @override
  String appShell34(String value1) {
    return 'Export failed: $value1';
  }

  @override
  String get appShell35 => 'Opened Project Snapshot Sharing Panel';

  @override
  String appShell36(String value1) {
    return 'Project sharing failed: $value1';
  }

  @override
  String areaDialogue1(String value1, String value2) {
    return 'Monthly dialogue 20 $value1 - $value2';
  }

  @override
  String areaDialogue2(String value1) {
    return 'Fool\'s Day... $value1';
  }

  @override
  String areaDialogue3(String value1) {
    return '$value1 Anniversary Dialogue';
  }

  @override
  String get areaDialogue4 => 'Other restricted dialogues';

  @override
  String get areaDialogue5 => 'Other updated/not classified';

  @override
  String areaDialogue6(String value1, String value2, String value3) {
    return 'Period $value1 $value2 (ID $value3)';
  }

  @override
  String get areaDialogue7 => 'Initial dialogue (inference)';

  @override
  String get areaDialogue8 => 'Type of dialogue';

  @override
  String get areaDialogue9 => 'Update Batch';

  @override
  String get areaDialogue10 => 'Unlock Activity';

  @override
  String get areaDialogue11 => 'Additional activities (in extrapolation)';

  @override
  String get areaDialogue12 => 'Archive Date';

  @override
  String get areaDialogue13 => 'Normal';

  @override
  String get areaDialogue14 => 'Limit';

  @override
  String get areaDialogue15 => 'Unclassified';

  @override
  String areaDialogue16(String value1) {
    return 'Other ($value1)';
  }

  @override
  String get areaDialogue17 => 'No activity associated/not classified';

  @override
  String get areaDialogue18 => 'Initial/special/not classified';

  @override
  String areaDialogue19(String value1) {
    return '$value1 Years';
  }

  @override
  String get areaDialogue20 => 'Year unknown';

  @override
  String get areaDialogue21 => 'No archive date set';

  @override
  String get areaDialogueRange1 =>
      'Please enter a positive number, TalkId, with a prefix for S';

  @override
  String get areaDialogueRange2 => 'Please enter a positive number ID';

  @override
  String get areaDialogueRange3 =>
      'TalkId range must have the same normal or special numbering at both ends';

  @override
  String get areaDialogueRange4 =>
      'The initial number cannot be greater than the end number';

  @override
  String get flashback1 => 'Card story';

  @override
  String get flashback2 => 'Event story';

  @override
  String get flashback3 => 'Main Sequence';

  @override
  String get flashback4 => 'Main story';

  @override
  String get flashback5 => 'Unknown play';

  @override
  String flashback6(String value1, String value2) {
    return 'Period $value1. $value2';
  }

  @override
  String flashback7(String value1, String value2) {
    return '$value1.. $value2';
  }

  @override
  String get projectSnapshot1 => 'Close';

  @override
  String projectSnapshot2(String value1) {
    return '$value1';
  }

  @override
  String get projectSnapshot3 => 'Unnamed Item';

  @override
  String get scriptDocument1 => 'ScenarioId is not a valid script.';

  @override
  String get scriptDocument2 =>
      'The current event is not consistent with the original script, please restore the original script event or use the old TXT';

  @override
  String get scriptDocument3 =>
      'The script, JSON. The top floor must be an object.';

  @override
  String get scriptDocument4 => 'scene';

  @override
  String get storyCatalog1 => 'Other';

  @override
  String get storyCatalog2 => 'Part 1';

  @override
  String get storyCatalog3 => 'Part 2';

  @override
  String storyCatalog4(String value1) {
    return 'Episode $value1';
  }

  @override
  String storyCatalog5(String value1) {
    return 'Event ID $value1';
  }

  @override
  String get storyCatalog6 => 'Unknown group';

  @override
  String storyCatalog7(String value1, String value2) {
    return 'Chapter $value1 $value2';
  }

  @override
  String storyCatalog8(String value1) {
    return 'Activity $value1';
  }

  @override
  String storyCatalog9(String value1) {
    return 'Role $value1';
  }

  @override
  String storyCatalog10(String value1) {
    return 'Map $value1';
  }

  @override
  String storyCatalog11(String value1) {
    return 'Dialogue $value1';
  }

  @override
  String storyCatalog12(String value1) {
    return 'Voice $value1';
  }

  @override
  String get storyCatalog13 => 'Spring Voice';

  @override
  String get storyCatalog14 => 'Summer Voice';

  @override
  String get storyCatalog15 => 'Fall Voice';

  @override
  String get storyCatalog16 => 'Winter Voice';

  @override
  String get storyCatalog17 => 'New Year\'s Voice';

  @override
  String get storyCatalog18 => 'Section Voice';

  @override
  String get storyCatalog19 => 'Valentine\'s Voice';

  @override
  String get storyCatalog20 => 'Daughter\'s Day Voice';

  @override
  String get storyCatalog21 => 'White Voice';

  @override
  String get storyCatalog22 => 'Fool\'s Day voice.';

  @override
  String get storyCatalog23 => 'The voice of the 7th Eve.';

  @override
  String get storyCatalog24 => 'Halloween voice.';

  @override
  String get storyCatalog25 => 'Christmas Voice';

  @override
  String get storyCatalog26 => 'End-of-year voice';

  @override
  String get storyCatalog27 => 'Birthday Voice';

  @override
  String get storyCatalog28 => 'Voice of the anniversary';

  @override
  String storyCatalog29(String value1) {
    return 'System Voice $value1';
  }

  @override
  String get storyCatalog30 => 'System Voice';

  @override
  String get storyCatalog31 => 'Birthday card';

  @override
  String storyCatalog32(String value1, String value2) {
    return '$value1 Word.. $value2';
  }

  @override
  String get storyCatalog33 => 'At 2500 hours.';

  @override
  String get storyLine1 => 'Untranslated';

  @override
  String get storyLine2 => 'Intentionally blank';

  @override
  String get storyLine3 => 'Follow the original';

  @override
  String get storyLine4 => 'Translated';

  @override
  String get storyLine5 => 'Narrator';

  @override
  String get storySource1 => 'Special story';

  @override
  String get storySource2 => 'Character story';

  @override
  String get storySource3 => 'Area conversations';

  @override
  String get storySource4 => 'Home screen voice lines';

  @override
  String get storySource5 => 'Auto';

  @override
  String get translationDocument1 => 'Reference translation';

  @override
  String get translationDocument2 => 'Translation';

  @override
  String translationDocument3(String value1) {
    return 'Match $value1';
  }

  @override
  String translationDocument4(String value1) {
    return 'Inconsistent type $value1';
  }

  @override
  String translationDocument5(String value1) {
    return 'Missing $value1';
  }

  @override
  String translationDocument6(String value1) {
    return 'Extra $value1';
  }

  @override
  String translationDocument7(
    String value1,
    String value2,
    String value3,
    String value4,
  ) {
    return 'Loaded $value1: Original $value2 Line, File $value3 Line ($value4)';
  }

  @override
  String translationDocument8(String value1, String value2) {
    return 'TXT v2 Line $value1: $value2';
  }

  @override
  String get translationDocument9 => 'Missing entry tags before text';

  @override
  String get translationDocument10 => 'The first valid line must be @version:2';

  @override
  String get translationDocument11 =>
      '@scenario Repeat or location is not valid';

  @override
  String translationDocument12(String value1) {
    return 'The script ID does not match the current script is $value1';
  }

  @override
  String get translationDocument13 => 'Missing @scenario';

  @override
  String get translationDocument14 => 'Unknown tab or entry tag format error';

  @override
  String get translationDocument15 =>
      'Error with entry number or speaker format';

  @override
  String translationDocument16(String value1) {
    return 'Repeat Entry@$value1';
  }

  @override
  String translationDocument17(String value1) {
    return 'Entry @$value1 Type or number does not match original script';
  }

  @override
  String get translationDocument18 =>
      'TXT v2 Missing version or script identifier';

  @override
  String translationDocument19(String value1) {
    return 'TXT v2 missing entry@ $value1';
  }

  @override
  String translationDocument20(String value1) {
    return 'Dialogue $value1 The speaker includes a line break';
  }

  @override
  String get translationRules1 =>
      'Please fill in the matching rules and check tips.';

  @override
  String get translationValidation1 => 'Translation is empty';

  @override
  String translationValidation2(String value1) {
    return 'Translations exceeding $value1 rows';
  }

  @override
  String translationValidation3(String value1) {
    return 'Proofread references exceeding $value1 rows';
  }

  @override
  String translationValidation4(String value1, String value2) {
    return 'Line $value1: $value2';
  }

  @override
  String translationValidation5(String value1) {
    return '$value1 Behavior empty';
  }

  @override
  String translationValidation6(String value1, String value2) {
    return '$value1 Line ellipses should be marked with a six-part stop \"$value2\"';
  }

  @override
  String translationValidation7(String value1) {
    return '$value1 Suggest full parenthesis for line [()”';
  }

  @override
  String translationValidation8(String value1) {
    return 'Word $value1 Suggests a Chinese pivot';
  }

  @override
  String translationValidation9(String value1) {
    return 'Line $value1: use “诶” instead of “欸”';
  }

  @override
  String translationValidation10(String value1) {
    return 'Missing point at end of line $value1';
  }

  @override
  String translationValidation11(String value1) {
    return 'Missing markers before $value1 row brackets/quote';
  }

  @override
  String translationValidation12(String value1) {
    return '$value1 Line Punctuation';
  }

  @override
  String translationValidation13(String value1, String value2) {
    return 'Line $value1 Weighted length exceeding $value2';
  }

  @override
  String translationValidation14(String value1) {
    return 'Use \"-\" in line $value1 breakout recommendation';
  }

  @override
  String backgroundDownload1(String displayName, String progress) {
    return 'Downloading: $displayName · $progress';
  }

  @override
  String backgroundDownload2(String displayName) {
    return 'Completed: $displayName';
  }

  @override
  String backgroundDownload3(String displayName) {
    return 'Download failed: $displayName';
  }

  @override
  String backgroundDownload4(String displayName) {
    return 'Paused: $displayName';
  }

  @override
  String backgroundDownload5(String displayName) {
    return 'Canceled: $displayName';
  }

  @override
  String backgroundDownload6(String value1) {
    return 'Backstage download failed $value1';
  }

  @override
  String get backgroundDownload7 =>
      'The background download task could not be found';

  @override
  String get catalog1 => 'No available story data source';

  @override
  String catalog2(String value1) {
    return '$value1 Not JSON array';
  }

  @override
  String get catalog3 =>
      'The directory returned by the server is not valid JSON';

  @override
  String catalog4(String value1, String value2) {
    return 'Cannot load $value1: $value2';
  }

  @override
  String get characters1 => 'No active role data source available';

  @override
  String get characters2 => 'Role directory is not a JSON array';

  @override
  String get downloadTasks1 => 'System did not accept background downloads';

  @override
  String get fileService1 => 'Download canceled';

  @override
  String get fileService2 => 'Only support HTTP/HTTPS download address';

  @override
  String get fileService3 => 'iOS only supports HTTPS download addresses';

  @override
  String get fileService4 => 'Invalid card artwork asset bundle name';

  @override
  String get fileService5 => 'Unsupported card artwork format';

  @override
  String fileService6(String value1) {
    return 'Card artwork saved, but the share menu could not open: $value1';
  }

  @override
  String fileService7(String value1, String value2) {
    return 'Saved to artwork/ $value1/ $value2';
  }

  @override
  String get fileService8 => 'Export translation files';

  @override
  String get fileService9 => 'Export Project Snapshot';

  @override
  String fileService10(String value1) {
    return 'Sekai Text Translation File: $value1';
  }

  @override
  String fileService11(String value1) {
    return 'Sekai Text project snapshot: $value1';
  }

  @override
  String get fileService12 => 'Download directory does not exist';

  @override
  String get fileService13 => 'Could not open download directory';

  @override
  String fileService14(String value1) {
    return 'Server returns HTTP $value1';
  }

  @override
  String get fileService15 => 'Resources exceeding size limits';

  @override
  String get fileService16 =>
      'Download file path is not in the application download directory';

  @override
  String get mediaCache1 => 'Media resources are empty';

  @override
  String get mediaStore1 => 'The server did not return the picture';

  @override
  String get mediaStore2 => 'No photo address available';

  @override
  String get storageRoot1 => 'Cannot find selected directory';

  @override
  String get storageRoot2 =>
      'The selected directory is not available, using the default directory for the time being. The original file is still in the original directory.';

  @override
  String get storageRoot3 =>
      'The default directory is not written and has been changed to the application support directory.';

  @override
  String get storageRoot4 =>
      'The old media cache has not been relocated and the pictures and voices will be re-downloaded as required.';

  @override
  String get storageRoot5 =>
      'Some old items or downloads cannot be copied, and the original file remains in the document directory.';

  @override
  String get storageRoot6 =>
      'Select a local directory to read and write directly';

  @override
  String get storageRoot7 =>
      'A project or cache folder cannot be used as the data root';

  @override
  String get storageRoot8 =>
      'Select an empty folder or a previously used sekai Text root directory';

  @override
  String get storageRoot9 =>
      'Please enter a folder name without a path separator';

  @override
  String get voicePlayback1 => 'Voice ID is empty';

  @override
  String get voicePlayback2 => 'System voice ID format invalid';

  @override
  String get voicePlayback3 => 'Could not recognize short voice role';

  @override
  String get voicePlayback4 =>
      'The short voice clip unit could not be identified';

  @override
  String get voicePlayback5 =>
      'Could not establish a secure connection (TLS handshake failed)';

  @override
  String get voicePlayback6 => 'Unable to connect to server';

  @override
  String get voicePlayback7 => 'Connect or read timeout';

  @override
  String get voicePlayback8 => 'No voice resource address available';

  @override
  String get catalogFilters1 => 'Role Name';

  @override
  String get catalogFilters2 => 'Characters';

  @override
  String get catalogFilters3 => 'All Roles';

  @override
  String get catalogFilters4 => 'Rareness';

  @override
  String get catalogFilters5 => 'All rareness';

  @override
  String get catalogFilters6 => 'Clear Filter';

  @override
  String get catalogFilters7 => 'Directory Filter';

  @override
  String get catalogFilters8 => 'Event type';

  @override
  String get catalogFilters9 => 'All event types';

  @override
  String catalogPreviews1(String value1) {
    return 'Scene $value1';
  }

  @override
  String catalogPreviews2(String value1) {
    return 'Resource pack $value1';
  }

  @override
  String catalogPreviews3(String value1) {
    return 'Dialogue number $value1';
  }

  @override
  String catalogPreviews4(String value1) {
    return 'Unlock: $value1';
  }

  @override
  String catalogPreviews5(String value1) {
    return 'Add (infer): $value1';
  }

  @override
  String catalogPreviews6(String value1) {
    return 'Archive: $value1';
  }

  @override
  String catalogPreviews7(String value1) {
    return 'Script $value1';
  }

  @override
  String get catalogPreviews8 => 'Next grade';

  @override
  String catalogPreviews9(String value1) {
    return 'Unlock Condition $value1';
  }

  @override
  String catalogPreviews10(String value1) {
    return 'Voice $value1';
  }

  @override
  String get catalogPreviews11 => 'Image not yet loaded';

  @override
  String get catalogPreviews12 => 'Search activities';

  @override
  String get catalogPreviews13 => 'Search for special stories';

  @override
  String get catalogPreviews14 => 'Search Story';

  @override
  String get catalogPreviews15 => 'High to low, switch to low to high.';

  @override
  String get catalogPreviews16 => 'From low to high, switch from high to low.';

  @override
  String get catalogPreviews17 => 'All';

  @override
  String get catalogPreviews18 => 'No matching entries';

  @override
  String get catalogSelection1 => 'Marathon activities';

  @override
  String get catalogSelection2 => 'Happy Carnival.';

  @override
  String get catalogView1 => 'Directory not available for the time being';

  @override
  String get catalogView2 => 'Directory refreshing failed';

  @override
  String get catalogView3 => 'Check the connection to reload.';

  @override
  String get catalogView4 => 'Can still browse the last loaded directory.';

  @override
  String get catalogView5 => 'Reload';

  @override
  String get catalogView6 => 'Directory Load Details';

  @override
  String get catalogView7 => 'View Details';

  @override
  String get catalogView8 => 'Search for stories or chapters';

  @override
  String get catalogView9 => 'Clear Search';

  @override
  String get catalogView10 => 'Collapse Filter';

  @override
  String catalogView11(String value1) {
    return 'Add all download lists ($value1)';
  }

  @override
  String get catalogView12 => 'No map dialogue matching';

  @override
  String get catalogView13 => 'There\'s no match story.';

  @override
  String get catalogView14 => 'Preview of story pictures';

  @override
  String get catalogView15 => 'Magnify the active banner';

  @override
  String get catalogView16 => 'Select the story.';

  @override
  String get downloadExecution1 =>
      'Matching entries are already in the download list';

  @override
  String downloadExecution2(String value1) {
    return 'Added $value1 jobs to download';
  }

  @override
  String downloadExecution3(String value1) {
    return 'Failed to add download list:$value1';
  }

  @override
  String downloadExecution4(String value1, String value2) {
    return 'Processed $value1 download, failed $value2';
  }

  @override
  String downloadExecution5(String value1) {
    return 'Download failed: $value1';
  }

  @override
  String downloadExecution6(String value1) {
    return 'Downloaded and opened: $value1';
  }

  @override
  String downloadExecution7(String value1) {
    return 'Generating: $value1';
  }

  @override
  String downloadExecution8(String value1) {
    return 'Generated and opened: $value1';
  }

  @override
  String get downloadExecution9 => 'Generated chapter, open from file list';

  @override
  String downloadExecution10(String value1) {
    return 'Failed to generate: $value1';
  }

  @override
  String downloadExecution11(String value1) {
    return 'Presented $value1 Download Tasks';
  }

  @override
  String downloadExecution12(String value1) {
    return 'Downloaded $value1 chapters';
  }

  @override
  String downloadExecution13(String value1) {
    return 'Generated $value1 scripts';
  }

  @override
  String downloadExecution14(String value1) {
    return 'Skip $value1 completed or downloaded chapters';
  }

  @override
  String downloadExecution15(String value1) {
    return 'Failed $value1';
  }

  @override
  String get downloadExecution16 => 'Canceling downloads...';

  @override
  String downloadExecution17(String value1) {
    return 'Downloading: $value1';
  }

  @override
  String get downloadExecution18 => 'There is no editable event in the script';

  @override
  String downloadExecution19(String value1) {
    return 'Downloading from backup source: $value1';
  }

  @override
  String get downloadExecution20 => 'Downloaded Chapters, open from File List';

  @override
  String get downloadExecution21 =>
      'Download paused. Resume it from the task list.';

  @override
  String downloadFileActions1(String value1) {
    return 'Download completed: $value1';
  }

  @override
  String get downloadFileActions2 =>
      'Pause the current download before removing the task.';

  @override
  String get downloadFileActions3 => 'Can not open message';

  @override
  String get downloadFileActions4 => 'Remove Download Record?';

  @override
  String downloadFileActions5(String value1) {
    return 'The background task of \'$value1 \'will be cancelled and the task log removed.';
  }

  @override
  String get downloadFileActions6 =>
      'Only removes the task record, and not deletes the downloaded file.';

  @override
  String get downloadFileActions7 => 'Cancel and Remove';

  @override
  String get downloadFileActions8 => 'Remove';

  @override
  String get downloadFileActions9 => 'Download task removed';

  @override
  String get downloadFileActions10 => 'No record of completed tasks';

  @override
  String downloadFileActions11(String value1) {
    return 'Cleared $value1 completed record';
  }

  @override
  String get downloadFileActions12 => 'To be downloaded';

  @override
  String get downloadFileActions13 => 'Waiting';

  @override
  String get downloadFileActions14 => 'Last run aborted';

  @override
  String get downloadFileActions15 => 'Paused';

  @override
  String get downloadFileActions16 => 'Completed';

  @override
  String get downloadFileActions17 => 'Failed';

  @override
  String get downloadFileActions18 => 'Canceled';

  @override
  String downloadFileActions19(String value1) {
    return 'Opened $value1';
  }

  @override
  String downloadFileActions20(String value1) {
    return 'It\'s not an identifiable script.$value1';
  }

  @override
  String get downloadFileActions21 => 'Delete Downloaded Files?';

  @override
  String downloadFileActions22(String value1) {
    return 'Deletes \'$value1 from the application download directory, without prejudice to local translation items.';
  }

  @override
  String get downloadFileActions23 => 'Delete';

  @override
  String downloadFileActions24(String value1) {
    return 'Deleted $value1';
  }

  @override
  String downloadFileActions25(String value1) {
    return 'Failed to delete file: $value1';
  }

  @override
  String downloadFileActions26(String value1, String value2) {
    return '$value1 Failed: $value2';
  }

  @override
  String get downloadFileActions27 => 'Share File';

  @override
  String get downloadFileActions28 => 'Open Folder';

  @override
  String get downloadFileActions29 => 'Open as a script';

  @override
  String get downloadFileActions30 => 'Delete Download File';

  @override
  String get downloadLists1 => 'No download tasks';

  @override
  String get downloadLists2 =>
      'Select the chapter to download in the story catalogue';

  @override
  String get downloadLists3 => 'Download Tasks';

  @override
  String get downloadLists4 => 'Cleanup completed';

  @override
  String get downloadLists5 => 'Download all pending tasks';

  @override
  String get downloadLists6 => 'Keep downloading.';

  @override
  String get downloadLists7 => 'Remove Task Record';

  @override
  String get downloadLists8 => 'Downloaded files not available';

  @override
  String get downloadLists9 => 'Filter by Category';

  @override
  String get downloadLists10 => 'All categories';

  @override
  String downloadLists11(String value1) {
    return '$value1 Documents';
  }

  @override
  String get downloadLists12 => 'File Operations';

  @override
  String get downloadPage1 => 'Stories';

  @override
  String get downloadPage2 => 'Story Catalogue';

  @override
  String get downloadPage3 => 'Tasks';

  @override
  String get downloadPage4 => 'Files';

  @override
  String get downloadPage5 => 'Downloaded files';

  @override
  String get downloadPage6 => 'Cannot save file settings for the same name';

  @override
  String downloadPage7(String value1) {
    return 'Document with the same name: $value1';
  }

  @override
  String get downloadPage8 => 'Skip';

  @override
  String get downloadPage9 => 'Replace';

  @override
  String get downloadPage10 => 'File with the same name: Skip';

  @override
  String get downloadPage11 => 'Document with the same name: Replace';

  @override
  String get downloadPage12 => 'Refresh Directory';

  @override
  String get downloadPage13 => 'Pause Download';

  @override
  String get downloadPage14 => 'Processing Chapters...';

  @override
  String get downloadPage15 => 'Check out the chapter.';

  @override
  String get downloadPage16 => 'Download and Open Chapters';

  @override
  String downloadPage17(String value1) {
    return 'Download selected chapter $value1';
  }

  @override
  String get editorCardPager1 => 'Previous Card';

  @override
  String get editorCardPager2 => 'Next card';

  @override
  String get editorCardProgress1 => 'Untranslated';

  @override
  String get editorCardProgress2 => 'translated';

  @override
  String get editorCardProgress3 => 'There are normative issues';

  @override
  String get editorCardProgress4 => 'Entry progress';

  @override
  String editorCardProgress5(String value1, String value2, String value3) {
    return 'Article $value1, total $value2, $value3';
  }

  @override
  String editorCardProgress6(String value1) {
    return 'Entry $value1';
  }

  @override
  String get editorDrop1 => 'Loading files, please try again later';

  @override
  String get editorDrop2 =>
      'Please drag the script and then load the translation files.';

  @override
  String get editorDrop3 => 'File is not readable or is not UTF-8 text';

  @override
  String get editorDrop4 => 'Untie it for the script.';

  @override
  String get editorDrop5 => 'Load proofreading references';

  @override
  String get editorDrop6 => 'Load the current translation';

  @override
  String get editorFiles1 => 'File does not contain script events';

  @override
  String editorFiles2(String value1) {
    return 'Loaded $value1 script events';
  }

  @override
  String editorFiles3(String value1) {
    return 'Reading script failed: $value1';
  }

  @override
  String get editorFiles4 => 'Please load the script, JSON.';

  @override
  String get editorFiles5 => 'No translation entries to load';

  @override
  String editorFiles6(String value1, String value2, String value3) {
    return 'Translation entry does not match script (original $value1 line, file $value2 line, type inconsistent $value3 line)';
  }

  @override
  String editorFiles7(String value1) {
    return 'Could not read the translation file: $value1';
  }

  @override
  String get editorFiles8 =>
      'Current proofread references, reference role names and redundant lines will be replaced by new files.';

  @override
  String get editorFiles9 =>
      'Current translations, role translations and redundant lines will be replaced by new documents.';

  @override
  String get editorFiles10 => 'TXT v2 (recommended)';

  @override
  String get editorFiles11 => 'Old TXT (reserved \\N)';

  @override
  String get editorFiles12 => 'Old TXT (do not save \\N)';

  @override
  String get editorFiles13 => 'Share translation';

  @override
  String get editorFiles14 => 'Export Translation';

  @override
  String editorFiles15(String value1, String value2) {
    return 'Untranslated Back $value1  Article. Intentional leave of absence $value2  Article';
  }

  @override
  String editorFiles16(String value1, String value2) {
    return 'There\'s a hint. $value1  Article$value2';
  }

  @override
  String editorFiles17(String value1) {
    return ' · $value1 extra entries';
  }

  @override
  String get editorFiles18 =>
      'The old TXT will return the text that was deliberately left empty.';

  @override
  String get editorFiles19 => 'Translation';

  @override
  String get editorFiles20 => 'Review';

  @override
  String get editorFiles21 => 'Final review';

  @override
  String get editorFiles22 => 'No Label';

  @override
  String get editorFiles23 => 'Export Title';

  @override
  String get editorFiles24 => 'Continue sharing';

  @override
  String get editorFiles25 => 'Continue Export';

  @override
  String get editorFiles26 => 'Opened System Sharing Panel';

  @override
  String get editorFiles27 => 'Exported translation TXT';

  @override
  String get editorFiles28 => 'Share';

  @override
  String get editorFiles29 => 'Export';

  @override
  String get editorFiles30 => 'Sekai Text proofreading report';

  @override
  String editorFiles31(String value1) {
    return 'Script: $value1';
  }

  @override
  String editorFiles32(String value1) {
    return 'Problem row: $value1';
  }

  @override
  String editorFiles33(String value1) {
    return 'Extra reference files: $value1 Rows';
  }

  @override
  String editorFiles34(String value1) {
    return 'Current translation multiple: $value1 Row';
  }

  @override
  String editorFiles35(String value1, String value2) {
    return 'Line $value1... $value2';
  }

  @override
  String editorFiles36(String value1) {
    return 'Original language: $value1';
  }

  @override
  String editorFiles37(String value1) {
    return 'Translation: $value1';
  }

  @override
  String editorFiles38(String value1) {
    return 'References: $value1';
  }

  @override
  String editorFiles39(String value1) {
    return 'Question: $value1';
  }

  @override
  String get editorFiles40 => 'Inconsistent roles/orders';

  @override
  String get editorFiles41 => 'Different from reference translation';

  @override
  String get editorFiles42 => 'Checking files for redundant lines:';

  @override
  String get editorFiles43 => 'Current translation is redundant line:';

  @override
  String get editorFiles44 => 'Exporting proof-reading reports';

  @override
  String get editorFiles45 => 'Exported Proofreading Problem Report';

  @override
  String get editorNavigation1 => 'Items without hints';

  @override
  String get editorNavigation2 => 'No untranslated entries';

  @override
  String get editorNavigation3 => 'No entries to be confirmed';

  @override
  String editorNavigation4(String value1) {
    return 'All entries shown, position to Article $value1';
  }

  @override
  String get editorPage1 => 'Saving Item...';

  @override
  String get editorPage2 => 'Saved to Item';

  @override
  String get editorPage3 => 'Failed to save the project, click to try again';

  @override
  String get editorPage4 => 'Unable to edit previous step';

  @override
  String get editorPage5 => 'Re-edited Previous';

  @override
  String get editorPage6 => 'Translation Editor';

  @override
  String editorPage7(String value1, String value2, String value3) {
    return '$value1 / $value2 Question $value3';
  }

  @override
  String get editorPage8 => 'Undo';

  @override
  String get editorPage9 => 'Redo';

  @override
  String get editorPage10 => 'Save';

  @override
  String get editorPage11 => 'Edit Tool';

  @override
  String get editorPage12 => 'Import';

  @override
  String get editorPage13 => 'Jump to Next';

  @override
  String get editorPage14 => 'Next Untranslated';

  @override
  String get editorPage15 => 'Next hint.';

  @override
  String get editorPage16 => 'Search';

  @override
  String get editorPage17 => 'Search for roles or text';

  @override
  String get editorPage18 => 'You can also enter an entry number';

  @override
  String get editorPage19 => 'Clear Search Key';

  @override
  String get editorPage20 => 'Filter & Working Mode';

  @override
  String get editorPage21 => 'Switch to List Mode';

  @override
  String get editorPage22 => 'Switch to Card Mode';

  @override
  String get editorPage23 => 'Card Mode';

  @override
  String get editorPage24 => 'List Mode';

  @override
  String get editorPage25 => 'No line matching';

  @override
  String get editorPage26 => 'Drag into scripts JSON or ASSET to start';

  @override
  String get editorPage27 => 'Import a script, JSON, start work.';

  @override
  String get editorPage28 => 'Import scripts';

  @override
  String get editorReview1 => 'Batch replacement translation';

  @override
  String get editorReview2 => 'Search for';

  @override
  String get editorReview3 => 'Replace with';

  @override
  String get editorReview4 => 'Search for content cannot be empty';

  @override
  String get editorReview5 => 'No matching translation found';

  @override
  String editorReview6(String value1) {
    return 'Replaced $value1 Translation';
  }

  @override
  String get editorReview7 => 'Empty all translations?';

  @override
  String get editorReview8 =>
      'This operation emptys the entire translation of the current project, but can be restored using the undo.';

  @override
  String get editorReview9 => 'Clear';

  @override
  String get editorReview10 => 'No translation currently available';

  @override
  String editorReview11(String value1) {
    return 'Cleared $value1 line translation';
  }

  @override
  String get editorReview12 => 'Clear proofread reference?';

  @override
  String get editorReview13 =>
      'Reference translations, reference role names and redundant reference lines are removed; the current translation will not change.';

  @override
  String get editorReview14 => 'Clear';

  @override
  String get editorReview15 => 'No proofreading currently available';

  @override
  String editorReview16(String value1) {
    return 'Cleared $value1 proofread reference';
  }

  @override
  String get editorReview17 => 'Fill the translation in the original language?';

  @override
  String get editorReview18 =>
      'You can overwrite the current translation and role translation, and then fill the contents with the undoback.';

  @override
  String get editorReview19 => 'Fill';

  @override
  String get editorReview20 => 'Original filled';

  @override
  String editorReview21(String value1) {
    return 'Filled in original $value1 rows';
  }

  @override
  String get editorReview22 => 'There are no white points to be regulated';

  @override
  String editorReview23(String value1) {
    return 'Regulated $value1 Line Pair';
  }

  @override
  String get editorReview24 => 'Translator Extra Entry';

  @override
  String get editorReview25 => 'Proofreading file multiple entries';

  @override
  String editorReview26(String value1) {
    return 'Check Results (row $value1)';
  }

  @override
  String get editorReview27 => 'There\'s no problem.';

  @override
  String editorReview28(String value1) {
    return 'Additional dialogue after line $value1';
  }

  @override
  String get editorReview29 => 'Delete Event?';

  @override
  String editorReview30(String value1, String value2) {
    return 'Line $value1 “$value2” and its current translation will be deleted.';
  }

  @override
  String get editorReview31 => 'Event deleted';

  @override
  String get editorReview32 =>
      'Only merge adjacent events with identical roles';

  @override
  String get editorReview33 => 'Merged Current Event with Next Event';

  @override
  String get editorReview34 => 'It\'s already the first line.';

  @override
  String get editorReview35 => 'It\'s already the last line.';

  @override
  String get editorReview36 => 'Moved up current event';

  @override
  String get editorReview37 => 'Moved down current event';

  @override
  String get editorReview38 => 'The selected event cannot continue up';

  @override
  String get editorReview39 => 'The selected event cannot continue down';

  @override
  String get editorReview40 => 'Moved the selected event up in batch';

  @override
  String get editorReview41 => 'Moved selected event down in batch';

  @override
  String editorReview42(String value1) {
    return 'Batch Reorder (selected $value1 rows)';
  }

  @override
  String get editorReview43 => 'Move Selected Up';

  @override
  String get editorReview44 => 'Move Selected Down';

  @override
  String get editorReview45 => 'Completed';

  @override
  String get editorReview46 => 'Role Statistics';

  @override
  String get editorReview47 => 'No role dialogue for now';

  @override
  String editorReview48(String value1, String value2, String value3) {
    return '$value1 / $value2 Line translated $value3 Word';
  }

  @override
  String get editorRules1 => 'Translation check and replacement rules';

  @override
  String get editorRules2 => 'Internal Punctuation and Word Check';

  @override
  String get editorRules3 => 'Internal Code Replace';

  @override
  String editorRules4(String value1, String value2) {
    return '$value1 · $value2';
  }

  @override
  String get editorRules5 => 'Inspection';

  @override
  String get editorRules6 => 'Remove Rule';

  @override
  String get editorRules7 => 'Add Rules';

  @override
  String get editorRules8 => 'Add Translation Rules';

  @override
  String get editorRules9 => 'Edit Translation Rules';

  @override
  String get editorRules10 => 'Rule Type';

  @override
  String get editorRules11 => 'Hints on Matching';

  @override
  String get editorRules12 => 'Replace when matching';

  @override
  String get editorRules13 => 'Regular Expression';

  @override
  String get editorRules14 => 'Hint text';

  @override
  String get editorRules15 => 'Replace Text';

  @override
  String get editorRules16 => 'Available \$1 Reference Capture Group';

  @override
  String get editorRules17 => 'Match the entire translation';

  @override
  String get editorRules18 => 'Check regular expressions and required content';

  @override
  String get editorRules19 => 'Save rules';

  @override
  String get editorTools1 => 'Only untranslated.';

  @override
  String get editorTools2 => 'It\'s just a question.';

  @override
  String get editorTools3 => 'It\'s just the difference.';

  @override
  String get editorTools4 => 'It\'s just the scene.';

  @override
  String get editorTools5 => 'It\'s like a flashback.';

  @override
  String get editorTools6 => 'Reset';

  @override
  String get editorTools7 => 'Open other scripts';

  @override
  String get editorTools8 => 'Import Translation';

  @override
  String get editorTools9 => 'Import reference translation';

  @override
  String get editorTools10 => 'Numbers and Entry';

  @override
  String get editorTools11 => 'Edit Field Fonts';

  @override
  String get editorTools12 => 'Text Break Mark';

  @override
  String get editorTools13 => 'Display and comparison';

  @override
  String get editorTools14 => 'Sync same scene translation';

  @override
  String get editorTools15 => 'Sync the same speaker \'s translation name';

  @override
  String get editorTools16 => 'Automatically regulate points and words';

  @override
  String get editorTools17 => 'Show reference translation';

  @override
  String get editorTools18 => 'Highlight reference differences';

  @override
  String get editorTools19 => 'Show translation on loading';

  @override
  String get editorTools20 => 'Modified after Highlight Load';

  @override
  String get editorTools21 => 'Save and Export';

  @override
  String get editorTools22 => 'Save to project';

  @override
  String get editorTools23 => 'Export Problem Report';

  @override
  String get editorTools24 => 'Inspection issues';

  @override
  String get editorTools25 => 'Check and replace rules';

  @override
  String get editorTools26 => 'Fill Original';

  @override
  String get editorTools27 => 'Normalize Punctuations';

  @override
  String get editorTools28 => 'Batch Reordering';

  @override
  String get editorTools29 => 'Clear proof references';

  @override
  String get editorTools30 => 'Empty translation';

  @override
  String get homePage1 => 'All projects';

  @override
  String get homePage2 => 'Not started';

  @override
  String get homePage3 => 'In translation.';

  @override
  String get homePage4 => 'Text processed';

  @override
  String get homePage5 => 'Recent Updates';

  @override
  String get homePage6 => 'First Update';

  @override
  String get homePage7 => 'Filename Upgrade';

  @override
  String get homePage8 => 'Filename Descending';

  @override
  String get homePage9 => 'Delete the item?';

  @override
  String homePage10(String value1) {
    return 'Delete$value1. Download the cache will not be deleted.';
  }

  @override
  String homePage11(String value1) {
    return 'Failed to delete item: $value1';
  }

  @override
  String get homePage12 => 'Project management';

  @override
  String get homePage13 => 'Import Item Snapshot';

  @override
  String get homePage14 => 'Search filename';

  @override
  String get homePage15 => 'Filter projects';

  @override
  String get homePage16 => 'Sort projects';

  @override
  String get homePage17 => 'Could not read local item';

  @override
  String get homePage18 => 'Try again';

  @override
  String get homePage19 => 'No eligible projects';

  @override
  String homePage20(String value1, String value2) {
    return 'Show $value1/ $value2 items';
  }

  @override
  String get homePage21 => 'Clear Search & Filter';

  @override
  String homePage22(String value1, String value2) {
    return 'Translation · Processed $value1 / $value2';
  }

  @override
  String homePage23(String value1) {
    return 'Pronouncer: $value1';
  }

  @override
  String get homePage24 => 'No reference translation imported';

  @override
  String get homePage25 => 'No match entry';

  @override
  String homePage26(String value1, String value2) {
    return 'Pronouncer. $value1/ $value2';
  }

  @override
  String homePage27(String value1) {
    return 'Reference translation has $value1 extra entries';
  }

  @override
  String get homePage28 => 'Project Operations';

  @override
  String get homePage29 => 'Share project snapshots';

  @override
  String get homePage30 => 'Delete Item';

  @override
  String homePage31(String value1) {
    return 'Jump to confirmation Article $value1';
  }

  @override
  String get homePage32 => 'Saved projects are unavailable';

  @override
  String get homePage33 =>
      'Opens local scripts, or downloads chapters from the Story Catalog.';

  @override
  String homePage34(String value1, String value2) {
    return 'Translator $value1 / $value2';
  }

  @override
  String get homePage35 => 'Open the script.';

  @override
  String get homePage36 => 'Continue editing';

  @override
  String get homePage37 => 'Download scripts';

  @override
  String get settingsPage1 => 'Clean up the download cache?';

  @override
  String get settingsPage2 =>
      'Downloaded scripts and the story catalog cache will be deleted. The current project will be kept.';

  @override
  String get settingsPage3 => 'Cleaning';

  @override
  String get settingsPage4 => 'Download and directory cache cleared';

  @override
  String get settingsPage5 => 'Show';

  @override
  String get settingsPage6 => 'Interface theme';

  @override
  String get settingsPage7 => 'Follow the system';

  @override
  String get settingsPage8 => 'Light';

  @override
  String get settingsPage9 => 'Dark';

  @override
  String get settingsPage10 => 'Text Size';

  @override
  String settingsPage11(String value1) {
    return '$value1. Commensurate with system font size';
  }

  @override
  String get settingsPage12 => 'Content & Storage';

  @override
  String get settingsPage13 => 'Clear downloaded script';

  @override
  String get settingsPage14 =>
      'Clean up the story catalogues and download tasks simultaneously.';

  @override
  String get settingsPage15 => 'Current Follow System Settings';

  @override
  String get settingsPage16 => 'Current Use Light Theme';

  @override
  String get settingsPage17 => 'Current Use of Dark Theme';

  @override
  String get settingsPage18 => 'Smaller';

  @override
  String get settingsPage19 => 'Bigger.';

  @override
  String get settingsPage20 => 'Super Large';

  @override
  String get settingsPage21 => 'Standard';

  @override
  String get dataSourceSetting1 => 'Story data source';

  @override
  String get dataSourceSetting2 =>
      'Discover, measure and switch sources by usability';

  @override
  String get mediaCacheSetting1 => 'Picture & Voice Cache';

  @override
  String get mediaCacheSetting2 => 'Press Recent Use Automatic Cleanup';

  @override
  String get mediaCacheSetting3 =>
      'The sound is downloaded for 30 days, and priority is given to clearing the longest unused resources when the capacity limit is reached. The files that are being tested are kept until they are stopped.';

  @override
  String get mediaCacheSetting4 => 'Clear pictures and voice immediately';

  @override
  String mediaCacheSetting5(String value1) {
    return 'Could not manage the media cache: $value1';
  }

  @override
  String get mediaCacheSetting6 => 'Reading';

  @override
  String get storageRootSetting1 => 'Data root folder';

  @override
  String get storageRootSetting2 => 'Current Directory';

  @override
  String get storageRootSetting3 => 'Use next time';

  @override
  String get storageRootSetting4 =>
      'Switches after restarting. Each directory saves items, downloads, caches, settings, and logs independently. The original file does not move, and the original directory can continue. Please finish downloading in the background.';

  @override
  String get storageRootSetting5 => 'Select Folder';

  @override
  String get storageRootSetting6 =>
      'Select an empty written folder or a used root directory';

  @override
  String get storageRootSetting7 => 'Use application inner directory';

  @override
  String get storageRootSetting8 => 'Restore Default Directory';

  @override
  String get storageRootSetting9 => 'Select File Root Directory';

  @override
  String get storageRootSetting10 => 'Apply Inner Directory';

  @override
  String get storageRootSetting11 => 'Folder Name';

  @override
  String get storageRootSetting12 => 'Use';

  @override
  String get storageRootSetting13 =>
      'Directory settings saved, effective after restarting application';

  @override
  String storageRootSetting14(String value1) {
    return 'Could not change the folder: $value1';
  }

  @override
  String storageRootSetting15(String value1) {
    return 'Use after restarting $value1';
  }

  @override
  String get editorLineCard1 => 'Insert Special Characters';

  @override
  String get editorLineCard2 =>
      'Convert all brackets and quotation marks in the translation of this article';

  @override
  String editorLineCard3(String value1) {
    return 'Convert to $value1';
  }

  @override
  String get editorLineCard4 => 'Organisation';

  @override
  String editorLineCard5(String value1) {
    return 'Event $value1';
  }

  @override
  String get editorLineCard6 => 'Convert brackets and quotation marks';

  @override
  String get editorLineCard7 => 'View Context';

  @override
  String get editorLineCard8 => 'Move to Previous Event';

  @override
  String get editorLineCard9 => 'Move to Next Event';

  @override
  String get editorLineCard10 => 'Add dialogue below';

  @override
  String get editorLineCard11 => 'Merge with Next Event';

  @override
  String get editorLineCard12 => 'Delete this event';

  @override
  String get editorLineCard13 => 'Add Event';

  @override
  String get editorLineCard14 => 'Location banner';

  @override
  String get editorLineCard15 => 'Location corner sign';

  @override
  String get editorLineCard16 => 'Inconsistent order';

  @override
  String get editorLineCard17 => 'Difference with reference';

  @override
  String get editorLineCard18 => 'References to different role names';

  @override
  String get editorLineCard19 => 'End dialogue box';

  @override
  String get editorLineCard20 => 'Vibration';

  @override
  String editorLineCard21(String value1) {
    return 'Suspected flashback... $value1';
  }

  @override
  String get editorLineCard22 => 'Flashback Source';

  @override
  String get editorLineCard23 => 'Voice ID';

  @override
  String get editorLineCard24 => 'Original text';

  @override
  String get editorLineCard25 => 'Reference translation';

  @override
  String get editorLineCard26 => 'Use body';

  @override
  String get editorLineCard27 => 'Use translation';

  @override
  String get editorLineCard28 => 'Translation on loading';

  @override
  String get editorLineCard29 => 'Speaker\'s name.';

  @override
  String get editorLineCard30 => 'Scene translation';

  @override
  String editorLineCard31(String value1) {
    return 'Cannot add line break, maximum $value1 rows';
  }

  @override
  String editorLineCard32(String value1, String value2) {
    return 'Maximum row weighted length $value1. Number of characters $value2';
  }

  @override
  String get voicePreview1 => 'Cache';

  @override
  String get voicePreview2 => 'Wait Wi-Fi';

  @override
  String get voicePreview3 => 'Cache';

  @override
  String get voicePreview4 => 'Cache not completed';

  @override
  String get voicePreview5 => 'Story Voice Cache';

  @override
  String get voicePreview6 => 'Pause precache';

  @override
  String get voicePreview7 => 'Recheck and Cache';

  @override
  String get voicePreview8 => 'Auto Cache Only at Wi-Fi';

  @override
  String get voicePreview9 =>
      'Manual auditions can still use the current network';

  @override
  String get voicePreview10 => 'Could not save voice cache settings';

  @override
  String voicePreview11(String value1) {
    return 'Voice... $value1';
  }

  @override
  String get voicePreview12 => 'Cancel Loading Voice';

  @override
  String get voicePreview13 => 'Pause Voice';

  @override
  String get voicePreview14 => 'Continue your voice.';

  @override
  String get voicePreview15 => 'Retry Voice';

  @override
  String get voicePreview16 => 'Play Voice';

  @override
  String get voicePreview17 => 'Loading original sound';

  @override
  String get voicePreview18 => 'Play original sound';

  @override
  String get voicePreview19 => 'The original sound is paused.';

  @override
  String get voicePreview20 => 'Original Play Failed';

  @override
  String get voicePreview21 => 'Pause the sound.';

  @override
  String get voicePreview22 => 'Continue the sound.';

  @override
  String get voicePreview23 => 'View playback error';

  @override
  String get voicePreview24 => 'Play Failed';

  @override
  String get voicePreview25 => 'Turn off the player';

  @override
  String get voicePreview26 => 'Voiceplay progress';

  @override
  String get areaDialogueFilters1 => 'Locations';

  @override
  String get areaDialogueFilters2 => 'All locations';

  @override
  String get areaDialogueFilters3 => 'Filter Method';

  @override
  String get areaDialogueFilters4 => 'Filter Conditions';

  @override
  String get areaDialogueFilters5 => 'Numbering range';

  @override
  String areaDialogueFilters6(String value1, String value2) {
    return '$value1 To $value2';
  }

  @override
  String get areaDialogueFilters7 => 'Unlimited';

  @override
  String get areaDialogueFilters8 => 'Numbering Type';

  @override
  String get areaDialogueFilters9 => 'Start Numbering';

  @override
  String get areaDialogueFilters10 => 'End Numbering';

  @override
  String get areaDialogueFilters11 => 'Clear Range';

  @override
  String get cardArtworkPreview1 => 'After training';

  @override
  String get cardArtworkPreview2 => 'Before training';

  @override
  String get cardArtworkPreview3 => 'Katou load failed. Try again.';

  @override
  String get cardArtworkPreview4 => 'Save card artwork';

  @override
  String get cardArtworkPreview5 => 'Saved';

  @override
  String get cardArtworkPreview6 => 'Share card artwork';

  @override
  String get catalogTabs1 => 'Main story';

  @override
  String get catalogTabs2 => 'Events';

  @override
  String get catalogTabs3 => 'Special';

  @override
  String get catalogTabs4 => 'Maps';

  @override
  String get catalogTabs5 => 'Voice';

  @override
  String chapterChecklist1(String value1) {
    return 'Chapter $value1';
  }

  @override
  String chapterChecklist2(String value1, String value2, String value3) {
    return '$value1  $value2/$value3';
  }

  @override
  String get chapterChecklist3 => 'Dialogue';

  @override
  String get chapterChecklist4 => 'Chapter';

  @override
  String get chapterChecklist5 => 'Switch to Year Raise';

  @override
  String get chapterChecklist6 => 'Switch to Year Decline';

  @override
  String get chapterChecklist7 => 'Unselect All';

  @override
  String get chapterChecklist8 => 'Select All';

  @override
  String get chapterChecklist9 => 'No chapter available';

  @override
  String get chapterChecklist10 => 'Dialogue information';

  @override
  String get chapterChecklist11 => 'Chapter Information';

  @override
  String get characterStoryFilters1 => 'Birthday';

  @override
  String characterStoryFilters2(String value1) {
    return '$value1 Star';
  }

  @override
  String get characterStoryPickerRow1 => 'The card.';

  @override
  String specialStoryPickerRow1(String value1) {
    return 'Start $value1';
  }

  @override
  String storyCardTitle1(String value1) {
    return 'End $value1';
  }

  @override
  String get storyCardTitle2 => 'Not provided';

  @override
  String storyCardTitle3(String value1) {
    return 'Activity serial number $value1';
  }

  @override
  String storyCardTitle4(String value1) {
    return '$value1 Chapters';
  }

  @override
  String get languageSetting => 'Language';

  @override
  String get languageSettingHint => 'Change the app display language';
}
