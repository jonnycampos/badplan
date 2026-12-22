import 'dart:io';

void main(List<String> args) {
  final bumpType = args.isNotEmpty ? args[0].toLowerCase() : 'patch';
  if (!['patch', 'minor', 'major', 'none'].contains(bumpType)) {
    stderr.writeln('Tipo de incremento no válido: $bumpType. Usa: patch, minor, major o none.');
    exit(1);
  }

  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    stderr.writeln('No se encontró pubspec.yaml');
    exit(1);
  }

  final content = pubspecFile.readAsStringSync();
  final versionRegex = RegExp(r'^version:\s*([0-9]+)\.([0-9]+)\.([0-9]+)\+([0-9]+)', multiLine: true);
  final match = versionRegex.firstMatch(content);

  if (match == null) {
    stderr.writeln('No se encontró el formato de versión "x.y.z+build" en pubspec.yaml');
    exit(1);
  }

  var major = int.parse(match.group(1)!);
  var minor = int.parse(match.group(2)!);
  var patch = int.parse(match.group(3)!);
  var build = int.parse(match.group(4)!);

  final oldVersion = '$major.$minor.$patch+$build';

  switch (bumpType) {
    case 'major':
      major += 1;
      minor = 0;
      patch = 0;
      build += 1;
      break;
    case 'minor':
      minor += 1;
      patch = 0;
      build += 1;
      break;
    case 'patch':
      patch += 1;
      build += 1;
      break;
    case 'none':
      build += 1;
      break;
  }

  final newSemantic = '$major.$minor.$patch';
  final newVersion = '$newSemantic+$build';

  final updatedContent = content.replaceFirst(
    match.group(0)!,
    'version: $newVersion',
  );

  pubspecFile.writeAsStringSync(updatedContent);

  print('Versión actualizada: $oldVersion -> $newVersion');

  final githubOutput = Platform.environment['GITHUB_OUTPUT'];
  if (githubOutput != null && githubOutput.isNotEmpty) {
    final outputFile = File(githubOutput);
    outputFile.writeAsStringSync(
      'new_version=$newVersion\nnew_semantic=$newSemantic\nnew_build=$build\nold_version=$oldVersion\n',
      mode: FileMode.append,
    );
  }
}
