import 'package:workmanager/workmanager.dart';
import 'package:med_lembrete_app/services/notification_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await NotificationService.init();
      await NotificationService.showNow(
        inputData?['id'] ?? 0,
        inputData?['title'] ?? 'Notificação',
        inputData?['body'] ?? '',
      );

      return Future.value(true);
    } catch (e) {
      print('❌ Erro no background task: $e');
      return Future.value(false);
    }
  });
}
