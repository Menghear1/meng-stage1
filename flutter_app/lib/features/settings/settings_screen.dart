import 'package:flutter/material.dart';

import '../../core/services/backend_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BackendService _service = BackendService();
  final TextEditingController _controller = TextEditingController();

  String _status = 'មិនទាន់បានត្រួតពិនិត្យ';
  bool _busy = false;
  bool _connected = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final saved = await _service.getBaseUrl();
      if (!mounted) return;
      _controller.text = saved;
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = 'មិនអាចផ្ទុក Backend URL បាន: $e';
      });
    }
  }

  Future<void> _save() async {
    if (_busy) return;

    if (_controller.text.trim().isEmpty) {
      _showMessage('សូមបញ្ចូល Backend URL ជាមុនសិន។');
      return;
    }

    setState(() {
      _busy = true;
    });

    try {
      final normalized = await _service.saveBaseUrl(_controller.text.trim());
      if (!mounted) return;
      _controller.text = normalized;
      setState(() {
        _status = 'URL ត្រូវបានរក្សាទុក។ មិនទាន់បាន Test Connection ទេ។';
        _connected = false;
      });
      _showMessage('បានរក្សាទុក Backend URL: $normalized');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = 'រក្សាទុកមិនបានសម្រេច: $e';
        _connected = false;
      });
      _showMessage('URL មិនត្រឹមត្រូវ: $e');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _check() async {
    if (_busy) return;

    if (_controller.text.trim().isEmpty) {
      _showMessage('សូមបញ្ចូល Backend URL ជាមុនសិន។');
      return;
    }

    setState(() {
      _busy = true;
      _connected = false;
      _status = 'កំពុងត្រួតពិនិត្យការភ្ជាប់...';
    });

    try {
      final normalized = await _service.saveBaseUrl(_controller.text.trim());
      if (!mounted) return;
      _controller.text = normalized;
      final result = await _service.checkHealth(overrideUrl: normalized);
      if (!mounted) return;
      setState(() {
        _connected = true;
        _status =
            'Connected Successfully!\n'
            'Service: ${result['service'] ?? 'FastAPI'}\n'
            'Version: ${result['version'] ?? 'Unknown'}';
      });
      _showMessage('Backend បានភ្ជាប់ជោគជ័យ!');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _connected = false;
        _status = 'មិនអាចភ្ជាប់ Backend បាន:\n$e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ការកំណត់'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'FastAPI Backend',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Android Emulator: http://10.0.2.2:8000\n'
            'ទូរស័ព្ទពិត៖ ប្រើ LAN IP របស់កុំព្យូទ័រ '
            '(ឧ. http://192.168.1.20:8000)',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            enabled: !_busy,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Backend Base URL',
              hintText: 'http://192.168.1.20:8000',
              prefixIcon: Icon(Icons.link),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : _save,
                  child: const Text('រក្សាទុក'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : _check,
                  child: _busy
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Test Connection'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _connected ? Icons.check_circle : Icons.info_outline,
                    color: _connected ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SelectableText(
                      _status,
                      style: TextStyle(
                        color: _connected ? Colors.green : null,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 32),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Mengបកប្រែរឿង'),
            subtitle: Text('Stage 1 Foundation • Version 1.0.0'),
          ),
        ],
      ),
    );
  }
}
