import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lifie_mobile/core/utils/logger.dart';

class TwoFactorSetupModal extends StatefulWidget {
  final String totpSecret;

  const TwoFactorSetupModal({
    super.key,
    required this.totpSecret,
  });

  @override
  TwoFactorSetupModalState createState() => TwoFactorSetupModalState();
}

class TwoFactorSetupModalState extends State<TwoFactorSetupModal> {
  final _logger = AppLogger();
  bool hasAuthenticatorApp = false;

  String get totpString => widget.totpSecret;

  static const platform = MethodChannel('com.yourapp/auth_detector');

  @override
  void initState() {
    super.initState();
    _checkForAuthenticatorApps();
  }

  Future<void> _checkForAuthenticatorApps() async {
    try {
      final bool result = await platform.invokeMethod('checkAuthApp');
      if (mounted) {
        setState(() {
          hasAuthenticatorApp = result;
        });
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to detect authenticator apps', e, stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Scan with Authenticator app',
                ),
                const SizedBox(height: 20),
                QrImageView(
                  backgroundColor: Colors.white,
                  data: totpString,
                  version: QrVersions.auto,
                  size: 180.0,
                ),
                const SizedBox(height: 20),
                if (hasAuthenticatorApp)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.link),
                    label: const Text('Add to Authenticator'),
                    onPressed: () async {
                      try {
                        if (await canLaunchUrl(Uri.parse(totpString))) {
                          await launchUrl(Uri.parse(totpString));
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Could not open link')),
                            );
                          }
                        }
                      } catch (e, stackTrace) {
                        _logger.error('Failed to launch authenticator app', e,
                            stackTrace);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Could not open link')),
                          );
                        }
                      }
                    },
                  ),
                const SizedBox(height: 20),
                const Text('Or enter the code manually:'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          totpString,
                          style: const TextStyle(letterSpacing: 1.5),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: totpString));
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Copied!')),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'In your Authenticator app, tap "+" and select "Enter key manually"',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void showTwoFactorModal(BuildContext context, String totpSecret) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => TwoFactorSetupModal(
      totpSecret: totpSecret,
    ),
  );
}
