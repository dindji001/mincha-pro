import 'dart:io';

void main() async {
  // Copy logoApp.png to all mipmap directories as ic_launcher.png
  final sourceFile = File('assets/images/logoApp.png');
  final mipmapDirs = [
    'android/app/src/main/res/mipmap-mdpi',
    'android/app/src/main/res/mipmap-hdpi',
    'android/app/src/main/res/mipmap-xhdpi',
    'android/app/src/main/res/mipmap-xxhdpi',
    'android/app/src/main/res/mipmap-xxxhdpi',
  ];

  if (await sourceFile.exists()) {
    final bytes = await sourceFile.readAsBytes();
    
    for (String dir in mipmapDirs) {
      final targetFile = File('$dir/ic_launcher.png');
      await Directory(dir).create(recursive: true);
      await targetFile.writeAsBytes(bytes);
      print('Created: ${targetFile.path}');
    }
    print('All launcher icons created successfully!');
  } else {
    print('Source file not found: ${sourceFile.path}');
  }
}
