import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/device_signal.dart';
import '../services/data_collector.dart';
import '../widgets/data_section.dart';

enum _Status { idle, collecting, sending, success, error }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _collector = DataCollector();
  DeviceSignal? _signal;
  _Status _status = _Status.idle;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _collect());
  }

  Future<void> _collect() async {
    setState(() {
      _status = _Status.collecting;
      _statusMessage = 'Collecting device signals…';
    });

    try {
      final signal = await _collector.collect(context);
      setState(() {
        _signal = signal;
        _status = _Status.success;
        _statusMessage = 'Collected at ${signal.collectedAt.toLocal()}';
      });
    } catch (e) {
      setState(() {
        _status = _Status.error;
        _statusMessage = 'Collection failed: $e';
      });
    }
  }

  Future<void> _send() async {
    if (_signal == null) return;

    setState(() {
      _status = _Status.sending;
      _statusMessage = 'Sending to webhook…';
    });

    try {
      final response = await http
          .post(
            Uri.parse(AppConfig.webhookEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(_signal!.toJson()),
          )
          .timeout(
            const Duration(seconds: AppConfig.requestTimeoutSeconds),
          );

      debugPrint('[HTTP] Status: ${response.statusCode}');
      debugPrint('[HTTP] Body: ${response.body}');

      setState(() {
        _status = _Status.success;
        _statusMessage = 'Sent! HTTP ${response.statusCode}';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sent successfully — HTTP ${response.statusCode}'),
            backgroundColor: Colors.green[700],
          ),
        );
      }
    } catch (e) {
      debugPrint('[HTTP] Error: $e');
      setState(() {
        _status = _Status.error;
        _statusMessage = 'Send failed: $e';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Send failed: $e'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    }
  }

  Widget _buildStatusBanner() {
    final (color, icon) = switch (_status) {
      _Status.idle => (Colors.grey[100]!, Icons.info_outline),
      _Status.collecting => (Colors.blue[50]!, Icons.hourglass_top),
      _Status.sending => (Colors.orange[50]!, Icons.upload),
      _Status.success => (Colors.green[50]!, Icons.check_circle_outline),
      _Status.error => (Colors.red[50]!, Icons.error_outline),
    };

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (_status == _Status.collecting || _status == _Status.sending)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(icon, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _statusMessage.isEmpty ? 'Ready' : _statusMessage,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Logger'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed:
                (_status == _Status.collecting || _status == _Status.sending)
                    ? null
                    : _collect,
          ),
          IconButton(
            icon: const Icon(Icons.send),
            tooltip: 'Send to webhook',
            onPressed:
                (_signal == null ||
                        _status == _Status.collecting ||
                        _status == _Status.sending)
                    ? null
                    : _send,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatusBanner(),
          Expanded(
            child: _signal == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    children: [
                      DataSection(title: 'Device Info', data: _signal!.deviceInfo, initiallyExpanded: true),
                      DataSection(title: 'App Info', data: _signal!.appInfo),
                      DataSection(title: 'Location', data: _signal!.location),
                      DataSection(title: 'Network', data: _signal!.network),
                      DataSection(title: 'Battery', data: _signal!.battery),
                      DataSection(title: 'Sensors', data: _signal!.sensors),
                      DataSection(title: 'Display', data: _signal!.display),
                      DataSection(title: 'System', data: _signal!.system),
                      const SizedBox(height: 24),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
