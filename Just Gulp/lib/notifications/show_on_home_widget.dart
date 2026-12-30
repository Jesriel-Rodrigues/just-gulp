import '../data/services/home_widget_service.dart';
import '../domain/models/reminder_settings.dart';
import '../ui/core/report_failure.dart';

/// Never fails, as the drink and the notices matter more than the widget.
Future<void> showOnHomeWidget(
  HomeWidgetService homeWidget,
  ReminderSettings settings,
  int totalMl,
  DateTime now,
) async {
  try {
    await homeWidget.show(
      WidgetContent(
        day: now,
        totalMl: totalMl,
        goalMl: settings.dailyGoalMl,
        drinkAmountMl: settings.defaultAmountMl,
      ),
    );
  } catch (error, stack) {
    reportFailure(error, stack);
  }
}
