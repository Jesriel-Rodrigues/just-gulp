import 'dart:async';
import 'dart:io';

import 'package:home_widget/home_widget.dart';

import '../../domain/goal.dart';
import '../../l10n/app_texts.dart';

/// What the widget on the home screen shows.
class WidgetContent {
  const WidgetContent({
    required this.day,
    required this.totalMl,
    required this.goalMl,
    required this.drinkAmountMl,
  });

  final DateTime day;
  final int totalMl;
  final int goalMl;

  /// Logged by the widget button.
  final int drinkAmountMl;
}

abstract interface class HomeWidgetService {
  Future<void> init();

  Future<void> show(WidgetContent content);
}

class AndroidHomeWidgetService implements HomeWidgetService {
  const AndroidHomeWidgetService(this._texts, {required this.onTap});

  final AppTexts _texts;

  /// Runs in the background, so it has to be a top-level function.
  final FutureOr<void> Function(Uri?) onTap;

  static int? amountOf(Uri? uri) =>
      int.tryParse(uri?.queryParameters['ml'] ?? '');

  @override
  Future<void> init() async {
    if (Platform.isAndroid) {
      await HomeWidget.registerInteractivityCallback(onTap);
    }
  }

  /// The keys are read by `TodayWidgetProvider.kt`.
  @override
  Future<void> show(WidgetContent content) async {
    if (!Platform.isAndroid) return;
    final day = content.day;
    final data = <String, Object>{
      // The widget shows an empty day by itself once this one is over.
      'day': [day.year, day.month, day.day].join('-'),
      'total': _texts.volume(content.totalMl),
      'empty': _texts.volume(0),
      'goal': _texts.l10n.ofGoal(_texts.volume(content.goalMl)),
      'level': (goalProgress(content.totalMl, content.goalMl) * 10000).round(),
      'button': '+ ${_texts.volume(content.drinkAmountMl)}',
      'amount': content.drinkAmountMl,
    };
    for (final MapEntry(:key, :value) in data.entries) {
      await HomeWidget.saveWidgetData<Object>(key, value);
    }
    await HomeWidget.updateWidget(androidName: 'TodayWidgetProvider');
  }
}
