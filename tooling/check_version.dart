import 'dart:io';

void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final match = RegExp(
    r'^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*$',
    multiLine: true,
  ).firstMatch(pubspec);
  if (match == null) {
    stderr.writeln('pubspec.yaml 中缺少有效的 version: x.y.z+build 声明');
    exitCode = 1;
    return;
  }

  final version = match.group(1)!;
  final build = int.parse(match.group(2)!);
  if (build < 1) {
    stderr.writeln('版本 $version 的 build number 必须大于 0');
    exitCode = 1;
    return;
  }

  stdout.writeln('版本检查通过：$version+$build');
}
