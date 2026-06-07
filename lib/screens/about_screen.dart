import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Student profile card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                    child: const Icon(
                      Icons.person,
                      size: 60,
                      color: AppTheme.primary,
                    ),
                    // Replace with: backgroundImage: AssetImage('assets/images/profile.jpg')
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Rahoz Ahmad Mahmood', // ← REPLACE WITH YOUR NAME
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Student ID: QIU23-0415', // ← REPLACE
                    style: TextStyle(color: AppTheme.textLight, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Course: Mobile Technology\nCode: ICT602', // ← REPLACE
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textLight, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    '© 2026 Rahoz Ahmad Mahmood . All Rights Reserved.',
                    style: TextStyle(color: AppTheme.textLight, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // App info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.bolt, color: Colors.amber, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Electricity Bill Estimator',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'A mobile application to estimate monthly electricity bills using Malaysia\'s TNB tiered tariff structure. '
                    'Track your usage, apply rebates, and manage billing records all in one place.',
                    style: TextStyle(
                      color: AppTheme.textMedium,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Version 1.0.0 | Built with Flutter & SQLite',
                    style: TextStyle(color: AppTheme.textLight, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // GitHub link
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF24292E),
                child: Icon(Icons.code, color: Colors.white, size: 20),
              ),
              title: const Text(
                'View Source on GitHub',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'https://github.com/rahoz-ahmad/electricity_bill_estimator.git',
              ), // ← REPLACE
              trailing: const Icon(Icons.open_in_new, color: AppTheme.primary),
              onTap: () => _launchUrl(
                'https://github.com/rahoz-ahmad/electricity_bill_estimator.git',
              ), // ← REPLACE
            ),
          ),
          const SizedBox(height: 12),

          // How to use
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.help_outline,
                        color: AppTheme.primary,
                        size: 22,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'How to Use This App',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _instructionStep(
                    '1',
                    'Open the Calculator Tab',
                    'Tap "Calculator" at the bottom to access the main bill estimator.',
                  ),
                  _instructionStep(
                    '2',
                    'Select Billing Month',
                    'Tap the "Billing Month" dropdown and choose the appropriate month (Jan – Dec).',
                  ),
                  _instructionStep(
                    '3',
                    'Enter Units Used',
                    'Type your electricity consumption in kWh. Valid range: 1 to 1000 kWh.',
                  ),
                  _instructionStep(
                    '4',
                    'Set Rebate Percentage',
                    'Drag the slider to set your rebate (0% – 5%). The current value is shown as a badge.',
                  ),
                  _instructionStep(
                    '5',
                    'Tap Calculate',
                    'Press the blue "Calculate" button. The result will appear below showing total charges and final cost after rebate.',
                  ),
                  _instructionStep(
                    '6',
                    'Save the Record',
                    'Tap "Save to Records" inside the result card to store it in the local database.',
                  ),
                  _instructionStep(
                    '7',
                    'View Saved Records',
                    'Go to the "Records" tab to see a list of all saved bills. Each row shows the month and final cost.',
                  ),
                  _instructionStep(
                    '8',
                    'Edit or Delete Records',
                    'Tap any record row to open its detail page. From there you can edit or delete the record.',
                  ),
                  _instructionStep(
                    '9',
                    'View Tariff Rates',
                    'Tap the "Rates" tab to see the full TNB block tariff table and sample calculations.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _instructionStep(String number, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppTheme.primary,
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppTheme.textLight,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
