// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'dart:typed_data';

// class NotificationService {
//   static final NotificationService _instance = NotificationService._internal();
//   factory NotificationService() => _instance;
//   NotificationService._internal();

//   final FlutterLocalNotificationsPlugin _plugin =
//       FlutterLocalNotificationsPlugin();

//   bool _initialized = false;

//   Future<void> initialize() async {
//     if (_initialized) return; // éviter double initialisation

//     const android = AndroidInitializationSettings('@mipmap/ic_launcher');
//     const ios = DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestSoundPermission: true,
//       requestBadgePermission: true,
//     );

//     await _plugin.initialize(
//       const InitializationSettings(android: android, iOS: ios),
//       onDidReceiveNotificationResponse: (NotificationResponse response) {
//         // action quand user clique sur la notification
//         debugPrint('Notification cliquée: ${response.payload}');
//       },
//     );

//     _initialized = true;
//     debugPrint('✅ NotificationService initialisé');
//   }

//   // ─────────────────────────────────────────────────────
//   // Méthode principale — appelée depuis supabase_service
//   // ─────────────────────────────────────────────────────
//   Future<void> afficherSelonScore(double riskScore) async {
//     if (!_initialized) await initialize();

//     debugPrint('📊 Risk score reçu: $riskScore');

//     if (riskScore >= 0.85) {
//       await _urgence();
//     } else if (riskScore >= 0.65) {
//       await _alerte();
//     } else if (riskScore >= 0.40) {
//       await _vigilance();
//     } else {
//       await _normal();
//     }
//   }

//   // ─────────────────────────────────────────────────────
//   // Méthode alternative si tu stockes un label string
//   // ex: status_predict = 'critique' / 'alerte' / 'normal'
//   // ─────────────────────────────────────────────────────
//   Future<void> afficherSelonStatus(String? status) async {
//     switch (status?.toLowerCase()) {
//       case 'critique':
//         await afficherSelonScore(0.90);
//         break;
//       case 'alerte':
//         await afficherSelonScore(0.70);
//         break;
//       case 'vigilance':
//         await afficherSelonScore(0.50);
//         break;
//       default:
//         await afficherSelonScore(0.10);
//     }
//   }

//   // ─────────────────────────────────────────────────────
//   // 🚨 CRITIQUE — score > 0.85
//   // Son fort + vibration longue + plein écran
//   // ─────────────────────────────────────────────────────
//   Future<void> _urgence() async {
//     final vibration = Int64List.fromList([0, 500, 200, 500, 200, 500]);

//     await _plugin.show(
//       0,
//       '🚨 URGENCE — Crise imminente !',
//       'Risque critique détecté. Agissez immédiatement.',
//       NotificationDetails(
//         android: AndroidNotificationDetails(
//           'avatar_urgence',
//           'Urgence AVATAR',
//           channelDescription: 'Crise imminente détectée',
//           importance: Importance.max,
//           // priority: Priority.max,
//           playSound: true,
//           enableVibration: true,
//           vibrationPattern: vibration,
//           color: Colors.red,
//           fullScreenIntent: true, // s'affiche écran verrouillé
//           ongoing: true, // ne peut pas être swipée
//         ),
//       ),
//       payload: 'urgence',
//     );
//     debugPrint('🚨 Notification URGENCE envoyée');
//   }

//   // ─────────────────────────────────────────────────────
//   // 🔴 ALERTE — score 0.65 à 0.85
//   // Son + vibration normale
//   // ─────────────────────────────────────────────────────
//   Future<void> _alerte() async {
//     await _plugin.show(
//       1,
//       '⚠️ Alerte — Risque élevé',
//       'Un risque de crise a été détecté.',
//       const NotificationDetails(
//         android: AndroidNotificationDetails(
//           'avatar_alerte',
//           'Alerte AVATAR',
//           channelDescription: 'Risque élevé détecté',
//           importance: Importance.high,
//           priority: Priority.high,
//           playSound: true,
//           enableVibration: true,
//           color: Colors.orange,
//         ),
//       ),
//       payload: 'alerte',
//     );
//     debugPrint('⚠️ Notification ALERTE envoyée');
//   }

//   // ─────────────────────────────────────────────────────
//   // 🟠 VIGILANCE — score 0.40 à 0.65
//   // Silencieux + vibration courte
//   // ─────────────────────────────────────────────────────
//   Future<void> _vigilance() async {
//     final vibration = Int64List.fromList([0, 200]);

//     await _plugin.show(
//       2,
//       '🟠 Vigilance requise',
//       'Vos paramètres méritent attention.',
//       NotificationDetails(
//         android: AndroidNotificationDetails(
//           'avatar_vigilance',
//           'Vigilance AVATAR',
//           channelDescription: 'Paramètres à surveiller',
//           importance: Importance.defaultImportance,
//           priority: Priority.defaultPriority,
//           playSound: false,
//           enableVibration: true,
//           vibrationPattern: vibration,
//           color: Colors.amber,
//         ),
//       ),
//       payload: 'vigilance',
//     );
//     debugPrint('🟠 Notification VIGILANCE envoyée');
//   }

//   // ─────────────────────────────────────────────────────
//   // 🟢 NORMAL — score < 0.40
//   // Complètement silencieux
//   // ─────────────────────────────────────────────────────
//   Future<void> _normal() async {
//     await _plugin.show(
//       3,
//       '🟢 Surveillance active',
//       'Tout va bien. Monitoring en cours.',
//       const NotificationDetails(
//         android: AndroidNotificationDetails(
//           'avatar_normal',
//           'Surveillance AVATAR',
//           channelDescription: 'Monitoring normal',
//           importance: Importance.low,
//           priority: Priority.low,
//           playSound: false,
//           enableVibration: false,
//         ),
//       ),
//       payload: 'normal',
//     );
//     debugPrint('🟢 Notification NORMAL envoyée');
//   }

//   // ─────────────────────────────────────────────────────
//   // Annuler une notification par id
//   // ─────────────────────────────────────────────────────
//   Future<void> annuler(int id) async {
//     await _plugin.cancel(id);
//   }

//   // Annuler toutes les notifications
//   Future<void> annulerTout() async {
//     await _plugin.cancelAll();
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:typed_data';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestSoundPermission: true,
      requestBadgePermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('Notification cliquée: ${response.payload}');
      },
    );

    // ✅ Demande la permission Android 13+ (API 33+)
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();

    _initialized = true;
    debugPrint('✅ NotificationService initialisé');
  }

  // ─────────────────────────────────────────────────────
  // Méthode principale — appelée depuis supabase_service
  // ─────────────────────────────────────────────────────
  Future<void> afficherSelonScore(double riskScore) async {
    if (!_initialized) await initialize();

    debugPrint('📊 Risk score reçu: $riskScore');

    if (riskScore >= 0.85) {
      await _urgence();
    } else if (riskScore >= 0.65) {
      await _alerte();
    } else if (riskScore >= 0.40) {
      await _vigilance();
    } else {
      await _normal();
    }
  }

  // ─────────────────────────────────────────────────────
  // ✅ CORRIGÉ — labels alignés avec ce que Supabase envoie
  // 'warning' / 'critical' / 'normal'
  // ─────────────────────────────────────────────────────
  Future<void> afficherSelonStatus(String? status) async {
    debugPrint('🔔 Status reçu: $status');

    switch (status?.toLowerCase().trim()) {
      case 'warning':
        await afficherSelonScore(0.80); // → _alerte()
        break;
      case 'critical':
        await afficherSelonScore(0.90); // → _urgence()
        break;
      case 'normal':
        await afficherSelonScore(0.10); // → _normal()
        break;
      default:
        debugPrint(
          '⚠️ Status inconnu: "$status" — aucune notification envoyée',
        );
        break;
    }
  }

  // ─────────────────────────────────────────────────────
  // 🚨 CRITIQUE — score > 0.85
  // ─────────────────────────────────────────────────────
  Future<void> _urgence() async {
    final vibration = Int64List.fromList([0, 500, 200, 500, 200, 500]);

    await _plugin.show(
      0,
      '🚨 URGENCE — Crise imminente !',
      'Risque critique détecté. Agissez immédiatement.',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'avatar_urgence',
          'Urgence AVATAR',
          channelDescription: 'Crise imminente détectée',
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          enableVibration: true,
          vibrationPattern: vibration,
          color: Colors.red,
          fullScreenIntent: true,
          ongoing: true,
        ),
      ),
      payload: 'urgence',
    );
    debugPrint('🚨 Notification URGENCE envoyée');
  }

  // ─────────────────────────────────────────────────────
  // 🔴 ALERTE — score 0.65 à 0.85
  // ─────────────────────────────────────────────────────
  Future<void> _alerte() async {
    await _plugin.show(
      1,
      '⚠️ Alerte — Risque élevé',
      'Un risque de crise a été détecté.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'avatar_alerte',
          'Alerte AVATAR',
          channelDescription: 'Risque élevé détecté',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          color: Colors.orange,
        ),
      ),
      payload: 'alerte',
    );
    debugPrint('⚠️ Notification ALERTE envoyée');
  }

  // ─────────────────────────────────────────────────────
  // 🟠 VIGILANCE — score 0.40 à 0.65
  // ─────────────────────────────────────────────────────
  Future<void> _vigilance() async {
    final vibration = Int64List.fromList([0, 200]);

    await _plugin.show(
      2,
      '🟠 Vigilance requise',
      'Vos paramètres méritent attention.',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'avatar_vigilance',
          'Vigilance AVATAR',
          channelDescription: 'Paramètres à surveiller',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          playSound: false,
          enableVibration: true,
          vibrationPattern: vibration,
          color: Colors.amber,
        ),
      ),
      payload: 'vigilance',
    );
    debugPrint('🟠 Notification VIGILANCE envoyée');
  }

  // ─────────────────────────────────────────────────────
  // 🟢 NORMAL — score < 0.40
  // ─────────────────────────────────────────────────────
  Future<void> _normal() async {
    await _plugin.show(
      3,
      '🟢 Surveillance active',
      'Tout va bien. Monitoring en cours.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'avatar_normal',
          'Surveillance AVATAR',
          channelDescription: 'Monitoring normal',
          importance: Importance.low,
          priority: Priority.low,
          playSound: false,
          enableVibration: false,
        ),
      ),
      payload: 'normal',
    );
    debugPrint('🟢 Notification NORMAL envoyée');
  }

  Future<void> annuler(int id) async => await _plugin.cancel(id);
  Future<void> annulerTout() async => await _plugin.cancelAll();
}
