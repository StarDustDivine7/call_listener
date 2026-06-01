import 'dart:async';

import 'package:call_lessener/domain/models/call_log.dart';
import 'package:call_log/call_log.dart' as call_log_package;


class RealCallLogService {
  static final RealCallLogService _instance = RealCallLogService._internal();
  final List<CallLog> _callLogs = [];
  final _controller = StreamController<List<CallLog>>.broadcast();
  static const int _pageSize = 20;

  factory RealCallLogService() {
    return _instance;
  }

  RealCallLogService._internal() {
    _loadRealCallLogs();
  }

  Stream<List<CallLog>> get callLogs => _controller.stream;

  /// Load real call logs from device
  Future<void> _loadRealCallLogs() async {
    try {
      final Iterable<call_log_package.CallLogEntry> entries = await call_log_package.CallLog.query();
      
      _callLogs.clear();
      
      for (var entry in entries) {
        try {
          final callLog = CallLog(
            id: entry.id?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
            phoneNumber: entry.number ?? 'Unknown',
            contactName: entry.name ?? entry.number ?? 'Unknown',
            timestamp: entry.timestamp != null 
                ? DateTime.fromMillisecondsSinceEpoch(entry.timestamp!) 
                : DateTime.now(),
            duration: Duration(seconds: entry.duration ?? 0),
            type: _mapCallType(entry.callType),
          );
          _callLogs.add(callLog);
        } catch (e) {
          print('⚠️ Error processing call log entry: $e');
          continue;
        }
      }

      // Sort by most recent first
      _callLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      print('✅ Loaded ${_callLogs.length} real call logs from device');
      _controller.add(_callLogs);
    } catch (e) {
      print('❌ Error loading real call logs: $e');
      _controller.addError('Failed to load call logs: $e');
    }
  }

  /// Map device call type to app call type
  CallType _mapCallType(dynamic deviceType) {
    final typeString = deviceType?.toString().split('.').last.toLowerCase() ?? '';
    switch (typeString) {
      case 'incoming':
        return CallType.incoming;
      case 'outgoing':
        return CallType.outgoing;
      case 'missed':
        return CallType.missed;
      case 'rejected':
        return CallType.rejected;
      case 'blocked':
        return CallType.blocked;
      default:
        return CallType.outgoing;
    }
  }

  /// Load call logs with pagination
  Future<void> loadCallLogs({int page = 0}) async {
    try {
      final start = page * _pageSize;
      final end = start + _pageSize;

      if (start >= _callLogs.length) {
        _controller.add([]);
        return;
      }

      final paginatedLogs = _callLogs.sublist(
        start,
        end < _callLogs.length ? end : _callLogs.length,
      );

      _controller.add(paginatedLogs);
    } catch (e) {
      print('❌ Error loading paginated call logs: $e');
      _controller.addError('Failed to load call logs: $e');
    }
  }

  /// Refresh call logs from device
  Future<void> refreshCallLogs() async {
    await _loadRealCallLogs();
  }

  /// Delete call logs
  Future<void> deleteCallLogs(List<String> ids) async {
    try {
      _callLogs.removeWhere((log) => ids.contains(log.id));
      _controller.add(_callLogs);
      print('✅ Deleted ${ids.length} call logs');
    } catch (e) {
      print('❌ Error deleting call logs: $e');
      _controller.addError('Failed to delete call logs: $e');
    }
  }

  /// Add new call to log
  Future<void> makeCall(String phoneNumber) async {
    try {
      final now = DateTime.now();
      final newCall = CallLog(
        id: 'call_${now.millisecondsSinceEpoch}',
        phoneNumber: phoneNumber,
        contactName: _getContactName(phoneNumber) ?? phoneNumber,
        timestamp: now,
        duration: const Duration(seconds: 0),
        type: CallType.outgoing,
      );

      _callLogs.insert(0, newCall);
      _controller.add(_callLogs);
      print('✅ Added new call to log: $phoneNumber');
    } catch (e) {
      print('❌ Error adding call to log: $e');
      _controller.addError('Failed to add call: $e');
    }
  }

  /// Get contact name from existing logs
  String? _getContactName(String phoneNumber) {
    try {
      return _callLogs
          .firstWhere(
            (log) =>
                log.phoneNumber.replaceAll(RegExp(r'[^0-9+]+'), '') ==
                phoneNumber.replaceAll(RegExp(r'[^0-9+]+'), ''),
          )
          .contactName;
    } catch (e) {
      return null;
    }
  }

  /// Get all call logs
  List<CallLog> getAllCallLogs() => _callLogs;

  /// Get call logs count
  int getCallLogsCount() => _callLogs.length;

  void dispose() {
    _controller.close();
  }
}
