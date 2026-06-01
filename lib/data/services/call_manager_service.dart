import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:url_launcher/url_launcher.dart';

class CallManagerService {
  static final CallManagerService _instance = CallManagerService._internal();

  factory CallManagerService() {
    return _instance;
  }

  CallManagerService._internal();

  /// Make a direct call using flutter_phone_direct_caller
  Future<bool> makeDirectCall(String phoneNumber) async {
    try {
      // Clean the phone number
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9+]+'), '');

      if (cleanNumber.isEmpty) {
        print('Invalid phone number');
        return false;
      }

      // Make the call
      await FlutterPhoneDirectCaller.callNumber(cleanNumber);
      return true;
    } catch (e) {
      print('Error making direct call: $e');
      // Fallback to URL launcher
      return await makeCallViaUrlLauncher(phoneNumber);
    }
  }

  /// Make a call using URL launcher (fallback method)
  Future<bool> makeCallViaUrlLauncher(String phoneNumber) async {
    try {
      // Clean the phone number
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9+]+'), '');

      if (cleanNumber.isEmpty) {
        print('Invalid phone number');
        return false;
      }

      final Uri launchUri = Uri(
        scheme: 'tel',
        path: cleanNumber,
      );

      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
        return true;
      } else {
        print('Could not launch phone call');
        return false;
      }
    } catch (e) {
      print('Error making call via URL launcher: $e');
      return false;
    }
  }

  /// Send SMS
  Future<bool> sendSMS(String phoneNumber, String message) async {
    try {
      // Clean the phone number
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9+]+'), '');

      if (cleanNumber.isEmpty) {
        print('Invalid phone number');
        return false;
      }

      final Uri launchUri = Uri(
        scheme: 'sms',
        path: cleanNumber,
        queryParameters: <String, String>{
          'body': message,
        },
      );

      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
        return true;
      } else {
        print('Could not launch SMS');
        return false;
      }
    } catch (e) {
      print('Error sending SMS: $e');
      return false;
    }
  }
}
