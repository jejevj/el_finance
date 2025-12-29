import 'dart:io';
import 'package:path/path.dart' as p;

void main(List<String> arguments) async {
  if (arguments.isEmpty) {
    _showError('Usage: dart run bin/make.dart <feature_name>');
    exit(1);
  }

  // 1. Prepare naming
  final featureName = arguments[0].toLowerCase().trim();

  if (!RegExp(r'^[a-z0-9_]+$').hasMatch(featureName)) {
    _showError('Invalid name: Use only lowercase and underscores.');
    exit(1);
  }

  final basePath = p.join('lib', 'features', featureName);
  final subFolders = ['screen', 'data', 'logic'];

  try {
    if (await Directory(basePath).exists()) {
      print('⚠️  Feature "$featureName" already exists. Exiting.');
      exit(0);
    }

    for (var folder in subFolders) {
      final folderPath = p.join(basePath, folder);
      await Directory(folderPath).create(recursive: true);

      final fileName = '${featureName}_$folder.dart';
      final filePath = p.join(folderPath, fileName);

      // --- CRITICAL FIX: PRE-CALCULATE CLASS NAMES HERE ---
      final String featCap = featureName.toCapitalized();
      final String foldCap = folder.toCapitalized();
      final String className = '$featCap$foldCap'; // e.g., ProfileScreen

      String content;

      if (folder == 'screen') {
        // Use the pre-calculated $className variable
        content =
            '''
import 'package:flutter/material.dart';

class $className extends StatefulWidget {
  const $className({super.key});

  @override
  State<$className> createState() => _${className}State();
}

class _${className}State extends State<$className> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('$className'),
      ),
      body: const Center(
        child: Text('$className Screen'),
      ),
    );
  }
}
''';
      } else {
        content =
            '''
class $className {
  // TODO: Implement $className
}
''';
      }

      await File(filePath).writeAsString(content);
      print('  ✅ Created: $filePath');
    }
    print('\n✨ Successfully generated "$featureName"!');
  } catch (e) {
    _showError('Error: $e');
    exit(1);
  }
}

void _showError(String message) {
  print('\x1B[31m[ERROR]\x1B[0m $message');
}

extension StringFormatting on String {
  // Safe capitalization logic
  String toCapitalized() =>
      isEmpty ? '' : '${this[0].toUpperCase()}${substring(1)}';
}
