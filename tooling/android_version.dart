import 'dart:io';

final _tag = RegExp(r'^v?([0-9]+)\.([0-9]+)\.([0-9]+)$');

({String version, int code, String filename}) androidVersion({
  required String? tag,
  required Iterable<String> candidates,
}) {
  var code = 0;
  var version = '';
  for (final value in tag == null ? candidates : [tag]) {
    final match = _tag.firstMatch(value);
    if (match == null) continue;
    final major = int.parse(match[1]!);
    final minor = int.parse(match[2]!);
    final patch = int.parse(match[3]!);
    if (major > 210000 || minor > 99 || patch > 99) {
      throw FormatException(
        'Version exceeds Android versionCode fields',
        value,
      );
    }
    final number = major * 10000 + minor * 100 + patch;
    if (number > 2100000000 || number == 0) {
      throw FormatException('Invalid Android versionCode', value);
    }
    if (number > code) {
      code = number;
      version = '$major.$minor.$patch';
    }
  }
  if (code == 0) throw FormatException('Missing valid Android version', tag);
  return (
    version: version,
    code: code,
    filename: 'SekaiText-${tag == null ? 'Nightly' : version}.apk',
  );
}

void main() {
  final env = Platform.environment;
  final tag = env['GITHUB_REF_TYPE'] == 'tag' ? env['GITHUB_REF_NAME']! : null;
  final candidates = <String>[];
  if (tag == null) {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*(\d+\.\d+\.\d+)\+\d+\s*$',
      multiLine: true,
    ).firstMatch(pubspec);
    if (version == null) throw const FormatException('Invalid pubspec version');
    final tags = Process.runSync('git', ['tag', '--merged', 'HEAD']);
    if (tags.exitCode != 0) throw StateError(tags.stderr.toString());
    candidates.add(version[1]!);
    candidates.addAll(tags.stdout.toString().split(RegExp(r'\r?\n')));
  }
  final result = androidVersion(tag: tag, candidates: candidates);
  stdout.writeln('version=${result.version}');
  stdout.writeln('code=${result.code}');
  stdout.writeln('filename=${result.filename}');
}
