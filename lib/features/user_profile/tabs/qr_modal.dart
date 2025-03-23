import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class TwoFactorSetupModal extends StatefulWidget {
  final String totpSecret;

  TwoFactorSetupModal({
    required this.totpSecret,
  });

  @override
  _TwoFactorSetupModalState createState() => _TwoFactorSetupModalState();
}

class _TwoFactorSetupModalState extends State<TwoFactorSetupModal> {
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
      setState(() {
        hasAuthenticatorApp = result;
      });
    } catch (e) {
      print('Failed to detect apps: $e');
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
                SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Scan with Authenticator app',
                ),
                SizedBox(height: 20),
                QrImageView(
                  backgroundColor: Colors.white,
                  data: totpString,
                  version: QrVersions.auto,
                  size: 180.0,
                ),
                SizedBox(height: 20),
                if (hasAuthenticatorApp)
                  ElevatedButton.icon(
                    icon: Icon(Icons.link),
                    label: Text('Add to Authenticator'),
                    onPressed: () async {
                      if (await canLaunch(totpString)) {
                        await launch(totpString);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Could not open link')),
                        );
                      }
                    },
                  ),
                SizedBox(height: 20),
                Text('Or enter the code manually:'),
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          totpString,
                          style: TextStyle(letterSpacing: 1.5),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: totpString));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Copied!')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'In your Authenticator app, tap "+" and select "Enter key manually"',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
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
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => TwoFactorSetupModal(
      totpSecret: totpSecret,
    ),
  );
}
