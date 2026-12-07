import 'package:home_widget/home_widget.dart';
import '../../exchange_rates/domain/entities.dart';
import '../../gold_calculator/domain/entities.dart';
import '../domain/widget_content.dart';

/// Pushes the latest locally available prices to the home-screen widgets.
/// Widgets refresh when the app updates data (and as the OS allows); they never fetch on their own.
class WidgetSyncService {
  static const appGroup = 'group.com.mizan.mizan'; // iOS App Group (see SETUP.md)
  static const androidProvider = 'MizanWidgetProvider';
  static const iosKind = 'MizanWidget';
  bool _ready = false;

  Future<void> update({List<ExchangeRate>? rates, LocalGoldPrice? gold, DateTime? updatedAt}) async {
    try {
      if (!_ready) {
        await HomeWidget.setAppGroupId(appGroup);
        _ready = true;
      }
      if (rates != null) await HomeWidget.saveWidgetData<String>('w_rates', WidgetContentBuilder.rates(rates));
      if (gold != null) await HomeWidget.saveWidgetData<String>('w_gold', WidgetContentBuilder.gold(gold));
      if (updatedAt != null) await HomeWidget.saveWidgetData<String>('w_updated', WidgetContentBuilder.updated(updatedAt));
      await HomeWidget.updateWidget(
        name: androidProvider,
        androidName: androidProvider,
        iOSName: iosKind,
        qualifiedAndroidName: 'com.mizan.mizan.$androidProvider',
      );
    } catch (_) {
      // Widgets are optional; never break the app because of them.
    }
  }
}
