import 'dart:async';
import 'package:call_lessener/domain/models/call_log.dart';
import 'package:flutter/foundation.dart';
import 'package:call_lessener/data/services/call_listener_service.dart';

class CallLogService {
  static final CallLogService _instance = CallLogService._internal();
  final List<CallLog> _callLogs = [];
  final _controller = StreamController<List<CallLog>>.broadcast();
  static const int _pageSize = 20;
  late CallListenerService _callListenerService;

  factory CallLogService() {
    return _instance;
  }

  CallLogService._internal() {
    // Initialize with mock data
    _initializeMockData();
    // Initialize call listener
    _callListenerService = CallListenerService();
    _initializeCallListener();
  }

  void _initializeCallListener() {
    _callListenerService.initializeCallListener();
  }

  void _initializeMockData() {
    final now = DateTime.now();
    final types = CallType.values;
    
    for (int i = 0; i < 100; i++) {
      final random = DateTime.now().millisecondsSinceEpoch % 5;
      final type = types[random];
      final duration = Duration(seconds: (i % 5 + 1) * 30);
      final timestamp = now.subtract(Duration(hours: i % 24, minutes: i * 3));
      
      _callLogs.add(
        CallLog(
          id: 'call_$i',
          phoneNumber: '+1 (555) ${100 + (i % 900)}-${1000 + (i % 9000)}',
          contactName: 'Contact ${i + 1}',
          timestamp: timestamp,
          duration: duration,
          type: type,
        ),
      );
    }
    
    // Sort by most recent first
    _callLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Stream<List<CallLog>> get callLogs => _controller.stream;

  Future<void> loadCallLogs({int page = 0}) async {
    // Check if controller is closed before adding events
    if (_controller.isClosed) return;
    
    final start = page * _pageSize;
    final end = start + _pageSize;
    
    if (start >= _callLogs.length) {
      if (!_controller.isClosed) {
        _controller.add([]);
      }
      return;
    }
    
    final paginatedLogs = _callLogs.sublist(
      start,
      end < _callLogs.length ? end : _callLogs.length,
    );
    
    if (!_controller.isClosed) {
      _controller.add(paginatedLogs);
    }
  }

  Future<void> deleteCallLogs(List<String> ids) async {
    _callLogs.removeWhere((log) => ids.contains(log.id));
    await loadCallLogs(page: 0);
  }

  Future<void> makeCall(
    String phoneNumber, {
    Duration duration = Duration.zero,
    bool isIncoming = false,
  }) async {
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
    await loadCallLogs(page: 0);
  }
  
  String? _getContactName(String phoneNumber) {
    try {
      return _callLogs.firstWhere((log) => log.phoneNumber == phoneNumber).contactName;
    } catch (e) {
      return null;
    }
  }

  void dispose() {
    _controller.close();
  }
}
