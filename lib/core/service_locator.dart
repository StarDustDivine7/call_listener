import 'package:call_lessener/data/services/real_call_log_service.dart';
import 'package:call_lessener/data/services/call_manager_service.dart';
import 'package:call_lessener/data/services/call_listener_service.dart';

/// Service Locator for managing all services
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  
  late RealCallLogService _callLogService;
  late CallManagerService _callManagerService;
  late CallListenerService _callListenerService;

  factory ServiceLocator() {
    return _instance;
  }

  ServiceLocator._internal();

  /// Initialize all services
  Future<void> initialize() async {
    try {
      // Initialize services
      _callLogService = RealCallLogService();
      _callManagerService = CallManagerService();
      _callListenerService = CallListenerService();
      
      // Initialize call listener
      await _callListenerService.initializeCallListener();
      
      // Refresh call logs from device
      await _callLogService.refreshCallLogs();
      
      print('✅ All services initialized successfully');
    } catch (e) {
      print('❌ Error initializing services: $e');
    }
  }

  /// Get RealCallLogService
  RealCallLogService get callLogService => _callLogService;

  /// Get CallManagerService
  CallManagerService get callManagerService => _callManagerService;

  /// Get CallListenerService
  CallListenerService get callListenerService => _callListenerService;

  /// Dispose all services
  void dispose() {
    try {
      _callListenerService.dispose();
      _callLogService.dispose();
      print('✅ All services disposed successfully');
    } catch (e) {
      print('❌ Error disposing services: $e');
    }
  }
}
