import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/config/app_config.dart';
import '../providers/settings_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/custom_button.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _apiKeyController = TextEditingController();
  bool _obscureApiKey = true;

  @override
  void initState() {
    super.initState();
    // Load initial API key from provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _apiKeyController.text = ref.read(settingsProvider).groqApiKey;
    });
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  void _saveApiKey(String val) {
    ref.read(settingsProvider.notifier).setGroqApiKey(val.trim());
  }

  Future<void> _handleGmailSignOut() async {
    await ref.read(authProvider.notifier).signOut();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Disconnected Gmail successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleGmailSignIn() async {
    try {
      await ref.read(authProvider.notifier).signIn();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully authenticated Gmail account.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google Sign-In failed: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final auth = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          children: [
            // Theme Switcher Tile
            GlassContainer(
              padding: 8,
              child: ListTile(
                leading: Icon(
                  settings.themeMode == ThemeMode.dark 
                      ? Icons.dark_mode_outlined 
                      : Icons.light_mode_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Theme Mode', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(settings.themeMode == ThemeMode.dark ? 'Dark Mode' : 'Light Mode'),
                trailing: Switch(
                  value: settings.themeMode == ThemeMode.light,
                  onChanged: (val) {
                    ref.read(settingsProvider.notifier).toggleTheme();
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Groq API Key Entry Card
            _buildSectionHeader('Groq API Configuration'),
            const SizedBox(height: 8),
            GlassContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'API Key',
                    style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black.withOpacity(0.2) : Colors.white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
                      ),
                    ),
                    child: TextField(
                      controller: _apiKeyController,
                      obscureText: _obscureApiKey,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Enter your gsk_... key',
                        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureApiKey ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey,
                            size: 18,
                          ),
                          onPressed: () => setState(() => _obscureApiKey = !_obscureApiKey),
                        ),
                      ),
                      onChanged: _saveApiKey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'If left blank, the app will run in Demo Mode with mock inbox streams.',
                    style: TextStyle(fontSize: 10.5, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 16),

                  // Model Selection Dropdown
                  const Text(
                    'LLM Model',
                    style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black.withOpacity(0.2) : Colors.white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: settings.groqModel,
                        isExpanded: true,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                        dropdownColor: isDark ? const Color(0xFF151821) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        items: AppConfig.groqModels.map((m) {
                          return DropdownMenuItem<String>(
                            value: m,
                            child: Text(m, style: const TextStyle(fontSize: 13.5)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            ref.read(settingsProvider.notifier).setGroqModel(val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Temperature Slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Temperature',
                        style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        settings.temperature.toStringAsFixed(1),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                      ),
                    ],
                  ),
                  Slider(
                    value: settings.temperature,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).setTemperature(val);
                    },
                  ),

                  // Max Tokens Slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Max Output Tokens',
                        style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        settings.maxTokens.toString(),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                      ),
                    ],
                  ),
                  Slider(
                    value: settings.maxTokens.toDouble(),
                    min: 1024,
                    max: 8192,
                    divisions: 7,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).setMaxTokens(val.toInt());
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Gmail Sign-in Management Card
            _buildSectionHeader('Google Authorization'),
            const SizedBox(height: 8),
            GlassContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        auth.isAuthenticated && !auth.isDemoMode 
                            ? Icons.check_circle 
                            : Icons.error_outline,
                        color: auth.isAuthenticated && !auth.isDemoMode ? Colors.green : Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              auth.isAuthenticated && !auth.isDemoMode 
                                  ? 'Gmail Account Connected' 
                                  : 'Gmail Account Disconnected',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            Text(
                              auth.isAuthenticated && !auth.isDemoMode 
                                  ? 'Authorized as ${auth.email}' 
                                  : 'Please authenticate to scan your inbox.',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (auth.isAuthenticated && !auth.isDemoMode)
                    CustomButton(
                      text: 'Disconnect Gmail',
                      isSecondary: true,
                      color: Colors.redAccent,
                      onPressed: _handleGmailSignOut,
                    )
                  else
                    CustomButton(
                      text: 'Connect Gmail Account',
                      icon: Icons.login,
                      onPressed: _handleGmailSignIn,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            CustomButton(
              text: 'Reset Settings to Default',
              isSecondary: true,
              color: Colors.blueGrey,
              onPressed: () {
                ref.read(settingsProvider.notifier).resetAll();
                _apiKeyController.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Settings reset successfully.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }
}
