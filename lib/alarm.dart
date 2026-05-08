import 'dart:math';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:idoso_ativo/main.dart';
import 'package:timezone/timezone.dart' as tz;

class Alarme {
  DateTime? selectedDateTime;

  Future<void> agendarAlarme(

      String nomeMedicacao, String quantidade, DateTime dateTime) async {
      int id= await gerarID();
      String dataFormatada = "${dateTime.day}/${dateTime.month}/${dateTime.year} - ${dateTime.hour}:${dateTime.minute}";

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id, 
      nomeMedicacao,
      "Dose: $quantidade - Horário: $dataFormatada",
      tz.TZDateTime.from(dateTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'alarm_channel',
          'Alarm Notifications',
          channelDescription: 'Channel for scheduled alarm notifications',
          importance: Importance.max,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound('alarm'),
          playSound: true,
          fullScreenIntent: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode
          .exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    print('agendado');
    print(dateTime);

  }

  Future<int> gerarID() async {
    int novoId;
    Random random = Random();
    novoId = random.nextInt(100000);

    while(await verificarID(novoId)){
      novoId = random.nextInt(100000);
    }

    return novoId;
  }

  Future<bool> verificarID(int id) async {
    List<PendingNotificationRequest> notificacoes =
        await flutterLocalNotificationsPlugin.pendingNotificationRequests();

    for (var notificacao in notificacoes) {
      if (notificacao.id == id) {
        return true;
      }
    }
    return false;
  }

  void listarAlarmesAgendados() async {
    List<PendingNotificationRequest> notificacoes =
        await flutterLocalNotificationsPlugin.pendingNotificationRequests();

    print(notificacoes);

    for (var notificacao in notificacoes) {
      print(
          "\n🔔 Alarme ID: ${notificacao.id}, Título: ${notificacao.title}, Corpo: ${notificacao.body}");
    }
  }
}
