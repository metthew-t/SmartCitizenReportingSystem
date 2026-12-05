import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Places an immediate, direct phone call to the Adama City 991 toll-free
/// incident hotline via Android's native `ACTION_CALL` intent (with automatic
/// `ACTION_DIAL` fallback if the user declines phone-call permission).
class EmergencyCallService {
  EmergencyCallService._();

  static const String hotlineNumber = '991';
  static const MethodChannel channel =
      MethodChannel('com.example.adama_smart_citizen/direct_call');

  static Future<String?> callHotline(
    BuildContext context, {
    String number = hotlineNumber,
    Future<bool> Function()? requestPermission,
  }) async {
    try {
      final hasPermission = await (requestPermission?.call() ?? _ensurePhonePermission());
      debugPrint('EmergencyCallService: CALL_PHONE permission granted=$hasPermission');

      final mode = await channel.invokeMethod<String>(
        'callNumber',
        {'number': number},
      );

      if (!context.mounted) return mode;

      if (mode == 'dialer') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('call_991_dialer_hint'.tr()),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return mode;
    } on PlatformException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('call_991_unavailable'.tr()),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return null;
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('call_991_unavailable'.tr()),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return null;
    }
  }

  static Future<bool> _ensurePhonePermission() async {
    try {
      var status = await Permission.phone.status;
      if (status.isGranted) return true;
      status = await Permission.phone.request();
      return status.isGranted;
    } catch (_) {
      // Allow native fallback to ACTION_DIAL if permission plugin isn't active.
      return false;
    }
  }
}
