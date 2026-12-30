import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/services/local_notification_service.dart';
import 'package:just_gulp/data/services/notification_service.dart';
import 'package:just_gulp/domain/volume.dart';
import 'package:just_gulp/l10n/app_texts.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

import '../../testing/localized_app.dart';

void _ignore(NotificationResponse _) {}

/// Checks what reaches the plugin's Android code.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tz_data.initializeTimeZones();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final service = LocalNotificationService(
    ptTexts,
    onBackgroundResponse: _ignore,
  );
  final at = DateTime(2030, 1, 2, 16);
  late List<MethodCall> calls;

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'canScheduleExactNotifications') return true;
      calls.add(call);
      if (call.method == 'initialize') return true;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  ScheduledNotice reminder({required bool repeatsDaily}) => ScheduledNotice(
    id: 1008,
    title: 'Hora de beber água',
    body: 'Um copo agora?',
    at: at,
    repeatsDaily: repeatsDaily,
    drinkAmountMl: 200,
  );

  test('a daily reminder repeats from its own date, not from today', () async {
    final notice = reminder(repeatsDaily: true);
    await service.schedule(notice);

    final call = calls.single;
    expect(call.method, 'periodicallyShowWithDuration');
    final arguments = call.arguments as Map;
    expect(arguments['id'], 1008);
    // Android counts the days from here, also after the phone restarts.
    expect(arguments['calledAt'], at.millisecondsSinceEpoch);
    expect(
      arguments['repeatIntervalMilliseconds'],
      Duration.millisecondsPerDay,
    );
    expect(arguments['payload'], notice.payload);
    final details = arguments['platformSpecifics'] as Map;
    expect(details['scheduleMode'], 'exactAllowWhileIdle');
    expect(details['actions'], hasLength(2));
  });

  test('a single reminder does not repeat', () async {
    await service.schedule(reminder(repeatsDaily: false));

    expect(calls.single.method, 'zonedSchedule');
    expect((calls.single.arguments as Map)['matchDateTimeComponents'], isNull);
  });

  test('on iPhone it only repeats at its time of day', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    IOSFlutterLocalNotificationsPlugin.registerWith();

    await service.schedule(reminder(repeatsDaily: true));

    expect(calls.single.method, 'zonedSchedule');
    expect(
      (calls.single.arguments as Map)['matchDateTimeComponents'],
      DateTimeComponents.time.index,
    );
  });

  test('opening names the channels in the language of the app', () async {
    const timeZone = MethodChannel('flutter_timezone');
    messenger.setMockMethodCallHandler(
      timeZone,
      (_) async => {'identifier': 'America/Sao_Paulo'},
    );
    addTearDown(() => messenger.setMockMethodCallHandler(timeZone, null));

    for (final (locale, names) in [
      (const Locale('pt'), ['Lembretes', 'Resumo do dia']),
      (const Locale('en'), ['Reminders', 'Daily summary']),
    ]) {
      calls.clear();
      await LocalNotificationService(
        AppTexts(locale, Measure.metric),
        onBackgroundResponse: _ignore,
      ).init();

      expect([
        for (final call in calls)
          if (call.method == 'createNotificationChannel')
            (call.arguments as Map)['name'],
      ], names);
    }
  });
}
