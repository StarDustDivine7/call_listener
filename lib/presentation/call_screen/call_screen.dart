import 'package:flutter/material.dart';
import 'package:call_lessener/data/services/call_log_service.dart';

import '../home_screen/home_screen.dart' show HomeScreen;

class CallScreen extends StatefulWidget {
  final String phoneNumber;
  final String contactName;
  final bool isIncoming;

  const CallScreen({
    super.key,
    required this.phoneNumber,
    required this.contactName,
    this.isIncoming = false,
  });

  @override
  _CallScreenState createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isKeypadVisible = false;
  bool _isCallConnected = false;
  Duration _callDuration = Duration.zero;
  late DateTime _callStartTime;

  @override
  void initState() {
    super.initState();
    _callStartTime = DateTime.now();
    _startCallTimer();
    
    // Simulate call connection after a delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isCallConnected = true);
      }
    });
  }

  void _startCallTimer() {
    // Update call duration every second
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _callDuration = DateTime.now().difference(_callStartTime);
        });
        _startCallTimer();
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    
    if (duration.inHours > 0) {
      return '$hours:$minutes:$seconds';
    } else {
      return '$minutes:$seconds';
    }
  }

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    // TODO: Implement actual mute functionality
  }

  void _toggleSpeaker() {
    setState(() => _isSpeakerOn = !_isSpeakerOn);
    // TODO: Implement speaker functionality
  }

  void _toggleKeypad() {
    setState(() => _isKeypadVisible = !_isKeypadVisible);
  }

  Future<void> _endCall() async {
    if (!mounted) return;
    
    // Calculate call duration
    final callDuration = DateTime.now().difference(_callStartTime);
    debugPrint('Ending call with duration: $callDuration');
    
    // Only save the call log if the call lasted more than 1 second
    if (callDuration > const Duration(seconds: 1)) {
      try {
        debugPrint('Saving call log...');
        await CallLogService().makeCall(
          widget.phoneNumber,
          duration: callDuration,
          isIncoming: widget.isIncoming,
        );
        debugPrint('Call log saved successfully');
      } catch (e) {
        debugPrint('Error saving call log: $e');
      }
    }
    
    if (mounted) {
      debugPrint('Navigating back...');
      
      // Check if we can pop the current route
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      } else {
        // If we can't pop, push a new HomeScreen and remove all previous routes
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => HomeScreen()),
          (route) => false,
        );
      }
      debugPrint('Navigation complete');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),
            // Contact Info
            Column(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[800],
                  child: const Icon(
                    Icons.person,
                    size: 60,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  widget.contactName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.phoneNumber,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isCallConnected 
                      ? _formatDuration(_callDuration)
                      : widget.isIncoming ? 'Incoming call' : 'Calling...',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Call Controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildCallControlButton(
                        icon: Icons.mic_off,
                        label: 'Mute',
                        isActive: _isMuted,
                        onPressed: _toggleMute,
                      ),
                      _buildCallControlButton(
                        icon: Icons.dialpad,
                        label: 'Keypad',
                        isActive: _isKeypadVisible,
                        onPressed: _toggleKeypad,
                      ),
                      _buildCallControlButton(
                        icon: Icons.volume_up,
                        label: 'Speaker',
                        isActive: _isSpeakerOn,
                        onPressed: _toggleSpeaker,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  // End Call Button
                  GestureDetector(
                    onTap: _endCall,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.call_end,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCallControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: isActive ? Colors.white24 : Colors.black26,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
