import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/config_service.dart';

class ApiKeySettingsWidget extends StatefulWidget {
  const ApiKeySettingsWidget({super.key});

  @override
  State<ApiKeySettingsWidget> createState() => _ApiKeySettingsWidgetState();
}

class _ApiKeySettingsWidgetState extends State<ApiKeySettingsWidget> {
  final TextEditingController _apiKeyController = TextEditingController();
  bool _isLoading = false;
  bool _hasUserKey = false;
  String _currentSource = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  Future<void> _loadCurrentSettings() async {
    setState(() => _isLoading = true);
    
    try {
      final hasKey = await ConfigService.hasUserApiKey();
      final source = await ConfigService.getApiKeySource();
      
      setState(() {
        _hasUserKey = hasKey;
        _currentSource = source;
      });
    } catch (e) {
      print('Error loading settings: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveApiKey() async {
    if (_apiKeyController.text.trim().isEmpty) {
      _showSnackBar('Please enter a valid API key', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      await ConfigService.setUserApiKey(_apiKeyController.text.trim());
      await _loadCurrentSettings();
      _apiKeyController.clear();
      _showSnackBar('API key saved successfully!');
    } catch (e) {
      _showSnackBar('Failed to save API key: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _clearApiKey() async {
    setState(() => _isLoading = true);
    
    try {
      await ConfigService.clearUserApiKey();
      await _loadCurrentSettings();
      _showSnackBar('API key cleared successfully!');
    } catch (e) {
      _showSnackBar('Failed to clear API key: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.key, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'API Key Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Current source info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current API Key Source:',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _currentSource,
                    style: TextStyle(
                      color: _currentSource.contains('Fallback') 
                          ? Colors.orange[700] 
                          : Colors.green[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (_currentSource.contains('Fallback'))
                    const Text(
                      '⚠️ Using fallback key - configure secure storage',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // API key input
            TextField(
              controller: _apiKeyController,
              decoration: const InputDecoration(
                labelText: 'Gemini API Key',
                hintText: 'Enter your Gemini API key',
                prefixIcon: Icon(Icons.vpn_key),
                border: OutlineInputBorder(),
              ),
              obscureText: true,
              maxLines: 1,
            ),
            
            const SizedBox(height: 8),
            
            // Help text
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[700], size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'How to get your API key:',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '1. Visit https://makersuite.google.com/app/apikey\n'
                    '2. Create a free account\n'
                    '3. Generate a new API key\n'
                    '4. Copy and paste it here',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveApiKey,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Key'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (_hasUserKey)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _clearApiKey,
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Security note
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.amber[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.security, color: Colors.amber[700], size: 16),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Your API key is stored securely on your device',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.amber[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
