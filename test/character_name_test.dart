// The character is called Nestiy in everything a person sees (owner, 29 Nov and 7 Dec 2026):
// design names (Eggi, Fairy, Green, White) may only appear in code comments and asset paths, and
// the app is My Grocery, never the old "Nestiy App".

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no design names or "Nestiy App" in the app\'s texts', () {
    final single = RegExp(r"'([^'\\]|\\.)*'");
    final double = RegExp(r'"([^"\\]|\\.)*"');
    final banned = RegExp(r'\b(Eggi|Fairy)\b|Nestiy App|\b(Green|White) (says|is|will)\b');
    final found = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final (n, line) in f.readAsLinesSync().indexed) {
        final code = line.trimLeft();
        if (code.startsWith('//')) continue;
        for (final m in [...single.allMatches(code), ...double.allMatches(code)]) {
          final text = m.group(0)!;
          if (text.contains('assets/')) continue; // asset paths keep their folder names
          if (banned.hasMatch(text)) found.add('${f.path}:${n + 1}: $text');
        }
      }
    }
    expect(found, isEmpty);
  });

  test('the iPhone and Android app names and the Android package', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(RegExp(r'<key>CFBundleDisplayName</key>\s*<string>My Grocery</string>').hasMatch(plist), isTrue);
    expect(RegExp(r'<key>CFBundleName</key>\s*<string>My Grocery</string>').hasMatch(plist), isTrue);
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(), contains('android:label="My Grocery"'));
    // Android is its own Play app, com.nestiy.mygrocery (Dec 2026), registered in Firebase.
    expect(File('android/app/build.gradle.kts').readAsStringSync(), contains('applicationId = "com.nestiy.mygrocery"'));
    expect(File('android/app/google-services.json').readAsStringSync(), contains('"package_name": "com.nestiy.mygrocery"'));
    expect(File('lib/firebase_options.dart').readAsStringSync(), contains("1:482392428890:android:7772ac899755cd61f1a363"));
  });
}
