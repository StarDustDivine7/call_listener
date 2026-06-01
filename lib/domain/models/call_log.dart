import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum CallType { incoming, outgoing, missed, rejected, blocked }

class CallLog {
  final String id;
  final String phoneNumber;
  final String contactName;
  final DateTime timestamp;
  final Duration duration;
  final CallType type;
  bool isSelected;

  CallLog({
    required this.id,
    required this.phoneNumber,
    required this.contactName,
    required this.timestamp,
    required this.duration,
    required this.type,
    this.isSelected = false,
  });

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[timestamp.weekday - 1];
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  String get callTypeText {
    switch (type) {
      case CallType.incoming:
        return 'Incoming';
      case CallType.outgoing:
        return 'Outgoing';
      case CallType.missed:
        return 'Missed';
      case CallType.rejected:
        return 'Rejected';
      case CallType.blocked:
        return 'Blocked';
    }
  }

  IconData get callTypeIcon {
    switch (type) {
      case CallType.incoming:
        return Icons.call_received;
      case CallType.outgoing:
        return Icons.call_made;
      case CallType.missed:
        return Icons.call_missed;
      case CallType.rejected:
        return Icons.call_missed_outgoing;
      case CallType.blocked:
        return Icons.block;
    }
  }

  Color get callTypeColor {
    switch (type) {
      case CallType.incoming:
        return Colors.green;
      case CallType.outgoing:
        return Colors.blue;
      case CallType.missed:
      case CallType.rejected:
      case CallType.blocked:
        return Colors.red;
    }
  }
}
