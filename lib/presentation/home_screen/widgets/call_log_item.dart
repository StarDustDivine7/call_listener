import 'package:flutter/material.dart';
import 'package:call_lessener/domain/models/call_log.dart';

class CallLogItem extends StatelessWidget {
  final CallLog callLog;
  final bool isSelecting;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const CallLogItem({
    super.key,
    required this.callLog,
    this.isSelecting = false,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isMissedOrRejected = callLog.type == CallType.missed || callLog.type == CallType.rejected;
    final isIncoming = callLog.type == CallType.incoming;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isDarkMode ? const Color(0xFF1E1E2E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.3)
                : Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: callLog.callTypeColor.withOpacity(0.15),
                  child: Icon(
                    callLog.callTypeIcon,
                    color: callLog.callTypeColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        callLog.contactName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: isMissedOrRejected
                              ? Colors.red[400]
                              : (isDarkMode ? Colors.white : Colors.black87),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            isIncoming
                                ? Icons.call_received
                                : Icons.call_made,
                            size: 14,
                            color: callLog.callTypeColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${callLog.callTypeText} • ${_formatDuration(callLog.duration)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      callLog.formattedTime,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDarkMode ? Colors.grey[500] : Colors.grey[500],
                      ),
                    ),
                    if (isSelecting)
                      Checkbox(
                        value: callLog.isSelected,
                        onChanged: (_) => onTap?.call(),
                        activeColor: const Color(0xFF6366F1),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inSeconds == 0) return '0 sec';
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s';
    } else {
      return '${duration.inSeconds}s';
    }
  }
}
