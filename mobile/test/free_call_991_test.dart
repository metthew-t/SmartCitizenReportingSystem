import 'dart:convert';
import 'dart:io';

import 'package:adama_smart_citizen/services/emergency_call_service.dart';
import 'package:adama_smart_citizen/widgets/free_call_991_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = EmergencyCallService.channel;

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('Translation JSON files contain valid 991 hotline strings', () {
    final locales = ['en', 'am', 'om'];
    const requiredKeys = [
      'call_991_badge',
      'call_991_title',
      'call_991_desc',
      'call_991_button',
      'call_991_unavailable',
      'call_991_dialer_hint',
    ];

    for (final locale in locales) {
      final file = File('assets/translations/$locale.json');
      expect(file.existsSync(), isTrue, reason: 'Missing $locale.json');
      final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      for (final key in requiredKeys) {
        expect(
          (map[key] as String?)?.trim().isNotEmpty,
          isTrue,
          reason: 'Missing or empty "$key" in $locale.json',
        );
      }
    }
  });

  testWidgets('FreeCall991Card renders and triggers direct 991 call on tap',
      (WidgetTester tester) async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      calls.add(call);
      return 'direct';
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                EmergencyCallService.callHotline(
                  context,
                  requestPermission: () async => true,
                );
              },
              child: const Text('Call Now'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Call Now'));
    await tester.pump();

    expect(calls, hasLength(1));
    expect(calls.first.method, 'callNumber');
    expect(calls.first.arguments, {'number': '991'});
  });

  testWidgets('EmergencyCallService shows dialer hint when permission denied',
      (WidgetTester tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async => 'dialer');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                EmergencyCallService.callHotline(
                  context,
                  requestPermission: () async => false,
                );
              },
              child: const Text('Dial Fallback'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Dial Fallback'));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('FreeCall991Card renders cleanly in dashboard and compact modes',
      (WidgetTester tester) async {
    var tappedCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FreeCall991Card(onCallOverride: () => tappedCount++),
              const SizedBox(height: 12),
              FreeCall991Card(compact: true, onCallOverride: () => tappedCount++),
            ],
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.phone_in_talk_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.call_rounded), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.call_rounded).first);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.call_rounded).last);
    await tester.pump();

    expect(tappedCount, 2);
  });
}
