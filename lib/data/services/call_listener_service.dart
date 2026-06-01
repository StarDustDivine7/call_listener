import 'dart:async';

class CallListenerService {
  static final CallListenerService _instance = CallListenerService._internal();
  final _callStateController = StreamController<String>.broadcast();
  StreamSubscription? _phoneStateSubscription;

  factory CallListenerService() {
    return _instance;
  }

  CallListenerService._internal();

  Stream<String> get callStateStream => _callStateController.stream;

  Future<void> initializeCallListener() async {
    try {
      print('Call listener initialized successfully');
      _callStateController.add('initialized');
    } catch (e) {
      print('Error initializing call listener: $e');
    }
  }

  void _handleCallState(String state) {
    try {
      print('Call state: $state');
    } catch (e) {
      print('Error handling call state: $e');
    }
  }

  void dispose() {
    _phoneStateSubscription?.cancel();
    _callStateController.close();
  }
}
