// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// class LocalNotification {
//   static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
//   static void initialize() {
//     final InitializationSettings initSetting = InitializationSettings(
//       android: AndroidInitializationSettings('app_icon'),
//     );

//     _notificationsPlugin.initialize(initSetting);
//   }

//   static void display(RemoteMessage message) async {
//     try {
//       final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
//       final NotificationDetails notificationDetails = NotificationDetails(
//         android: AndroidNotificationDetails(
//           'iCareNotification',
//           'iCareNotification channel',
//           channelDescription: 'channel for iCare notification',
//           importance: Importance.max,
//           priority: Priority.max,
//         ),
//       );
//       await _notificationsPlugin.show(
//         id,
//         message.notification.title,
//         message.notification.body,
//         notificationDetails,
//         payload: 'asdkjfbikbasfjk',
//       );
//     } on Exception catch (e) {
//       print(e);
//     }
//   }
// }
