import 'package:call_lessener/presentation/home_screen/widgets/call_log_item.dart';
import 'package:call_lessener/presentation/home_screen/widgets/dial_pad.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:call_lessener/core/service_locator.dart';
import 'package:call_lessener/domain/models/call_log.dart';
import 'package:call_lessener/presentation/call_screen/call_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  late final ServiceLocator _serviceLocator;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<CallLog> _callLogs = [];
  bool _isLoading = false;
  bool _isSelecting = false;
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _serviceLocator = ServiceLocator();
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : const Color(0xFF6366F1),
        foregroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : const Color(0xFF6366F1),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF6366F1)
            : Colors.white,
        title: _isSelecting
            ? Text('${_selectedIds.length} selected')
            : const Text('Call Logs'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF6366F1),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search calls...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF2A2A3E)
                    : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) {},
            ),
          ),
          Expanded(
            child: Container(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF121212)
                  : Colors.grey[50],
              child: StreamBuilder<List<CallLog>>(
                stream: _serviceLocator.callLogService.callLogs,
                builder: (context, snapshot) {
                  // Update local state when stream receives data
                  if (snapshot.hasData) {
                    final callLogs = snapshot.data!;
                    if (!listEquals(_callLogs, callLogs)) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            _callLogs = callLogs;
                            _isLoading = false;
                          });
                        }
                      });
                    }
                  }

                  // Show loading state
                  if (_isLoading && _callLogs.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
                      ),
                    );
                  }

                  // Show error state
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }

                  // Show empty state
                  if (_callLogs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.call_end_rounded,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No calls yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your call history will appear here',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  // Show call logs list with refresh indicator
                  return RefreshIndicator(
                    onRefresh: _loadInitialData,
                    color: const Color(0xFF6366F1),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _callLogs.length,
                      itemBuilder: (context, index) {
                        final callLog = _callLogs[index];
                        return CallLogItem(
                          callLog: callLog,
                          isSelecting: _isSelecting,
                          onTap: () {
                            if (_isSelecting) {
                              _toggleSelection(callLog.id);
                            } else {
                              _makeCall(callLog.phoneNumber);
                            }
                          },
                          onLongPress: () {
                            setState(() {
                              _isSelecting = true;
                              _toggleSelection(callLog.id);
                            });
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _isSelecting
          ? FloatingActionButton.extended(
              onPressed: _deleteSelected,
              icon: const Icon(Icons.delete),
              label: const Text('Delete'),
              backgroundColor: Colors.red,
            )
          : FloatingActionButton(
              onPressed: () {
                _showDialPad(context);
              },
              child: const Icon(Icons.add_call),
            ),
    );
  }

  void _showDialPad(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const DialPad(),
    ).then((phoneNumber) {
      if (phoneNumber != null && phoneNumber.isNotEmpty) {
        _makeCall(phoneNumber);
      }
    });
  }
  Future<void> _loadInitialData() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });
    try {
      // Refresh call logs from device
      await _serviceLocator.callLogService.refreshCallLogs();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onScroll() {
    // Scroll listener - no pagination needed
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }

      if (_selectedIds.isEmpty) {
        _isSelecting = false;
      }
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    await _serviceLocator.callLogService.deleteCallLogs(_selectedIds.toList());
    setState(() {
      _selectedIds.clear();
      _isSelecting = false;
    });
  }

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

  Future<void> _makeCall(String phoneNumber) async {
    try {
      Navigator.of(context, rootNavigator: true).pop();
    } catch (e) {
      // Ignore if no route to pop
    }
    FocusScope.of(context).unfocus();
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9+]+'), '');

    if (cleanNumber.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid phone number'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Show call screen
      final callLog = await Navigator.of(context).push<CallLog>(
        MaterialPageRoute(
          builder: (context) => CallScreen(
            phoneNumber: cleanNumber,
            contactName: _getContactName(cleanNumber) ?? cleanNumber,
            isIncoming: false,
          ),
        ),
      );

      if (callLog != null && mounted) {
        // Make the actual call using CallManagerService
        final callSuccess = await _serviceLocator.callManagerService.makeDirectCall(cleanNumber);
        
        if (callSuccess) {
          await _serviceLocator.callLogService.makeCall(cleanNumber);
          await _loadInitialData();
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Call initiated successfully'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to initiate call'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error handling call: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
