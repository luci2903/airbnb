import 'package:flutter/material.dart';
import '../constants/api_constants.dart';
import '../constants/app_theme.dart';
import '../services/api_service.dart';

class ServerConfigDialog extends StatefulWidget {
  const ServerConfigDialog({super.key});

  @override
  State<ServerConfigDialog> createState() => _ServerConfigDialogState();
}

class _ServerConfigDialogState extends State<ServerConfigDialog> {
  late TextEditingController _urlController;
  bool _mockMode = ApiConstants.useMockFallbackNotifier.value;
  bool _isTesting = false;
  String? _testResult;
  bool? _testSuccess;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: ApiConstants.baseUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() {
      _isTesting = true;
      _testResult = null;
      _testSuccess = null;
    });

    ApiConstants.baseUrl = _urlController.text.trim();
    final api = ApiService();
    // Test a basic endpoint
    final res = await api.get('/lugares/search');

    if (mounted) {
      setState(() {
        _isTesting = false;
        // Even 405 Method Not Allowed means the server responded!
        if (res.statusCode != null && res.statusCode != 503) {
          _testSuccess = true;
          _testResult = 'Conexión exitosa (Status ${res.statusCode})';
        } else {
          _testSuccess = false;
          _testResult = res.errorMessage ?? 'Servidor inalcanzable';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.settings, color: AppTheme.primary),
          SizedBox(width: 8),
          Text('Configuración Backend', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'URL del Servidor API:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _urlController,
              decoration: InputDecoration(
                hintText: 'https://...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  tooltip: 'Restablecer por defecto',
                  onPressed: () {
                    _urlController.text = ApiConstants.defaultBaseUrl;
                  },
                ),
              ),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isTesting ? null : _testConnection,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade800,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              icon: _isTesting
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.network_check, size: 16),
              label: Text(_isTesting ? 'Probando...' : 'Probar Conexión'),
            ),
            if (_testResult != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _testSuccess == true ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _testSuccess == true ? Colors.green : Colors.red,
                    width: 0.8,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _testSuccess == true ? Icons.check_circle : Icons.error_outline,
                      size: 16,
                      color: _testSuccess == true ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _testResult!,
                        style: TextStyle(
                          fontSize: 12,
                          color: _testSuccess == true ? Colors.green.shade800 : Colors.red.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Divider(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Modo Respaldo / Pruebas Offline',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Permite usar la app normalmente si el túnel localtunnel está apagado o caído (503).',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
              value: _mockMode,
              activeThumbColor: AppTheme.primary,
              onChanged: (val) {
                setState(() {
                  _mockMode = val;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            ApiConstants.baseUrl = _urlController.text.trim();
            ApiConstants.useMockFallbackNotifier.value = _mockMode;
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Configuración guardada'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
