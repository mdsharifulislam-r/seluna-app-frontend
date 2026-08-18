import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/legal/presentation/screen/legal_content_screen.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalContentScreen(
      appBarTitle: 'Privacy Policy',
      headerIcon: Icons.shield_outlined,
      headerTitle: 'Privacy Policy',
      headerDescription:
          'Your privacy matters to us. This policy explains what data we collect, how we use it, and how you can control your information on Seluna.',
      sections: [
        LegalSection(
          title: 'Information We Collect',
          body:
              'We collect information you provide directly — such as your name, email, photos, travel preferences, and profile details. We also collect device information, usage data, and location data when you use the app.',
        ),
        LegalSection(
          title: 'How We Use Your Data',
          body:
              'Your data helps us personalize your experience, suggest travel matches, deliver notifications, improve our platform, and ensure community safety. We never sell your personal information to third parties.',
        ),
        LegalSection(
          title: 'Data Sharing',
          body:
              'We share limited data with trusted service providers who help us operate the platform (e.g., hosting, analytics). Your profile information is visible to other members as part of the matching experience.',
        ),
        LegalSection(
          title: 'Location Data',
          body:
              'With your permission, we collect location data to show relevant travel matches and destination-based features. You can disable location sharing in your device settings at any time.',
        ),
        LegalSection(
          title: 'Data Security',
          body:
              'We implement industry-standard encryption and security measures to protect your data. However, no system is completely secure, and we cannot guarantee absolute protection against unauthorized access.',
        ),
        LegalSection(
          title: 'Cookies & Tracking',
          body:
              'We use cookies and similar technologies to remember your preferences, analyze usage patterns, and improve performance. You can manage cookie settings through your browser or device preferences.',
        ),
        LegalSection(
          title: 'Your Rights',
          body:
              'You have the right to access, correct, or delete your personal data at any time. You can also request a copy of your data or withdraw consent for data processing by contacting our support team.',
        ),
        LegalSection(
          title: 'Data Retention',
          body:
              'We retain your data for as long as your account is active. After account deletion, we may retain certain data for a limited period to comply with legal obligations and resolve disputes.',
        ),
        LegalSection(
          title: 'Policy Updates',
          body:
              'We may update this Privacy Policy from time to time. We will notify you of material changes via email or in-app notification. Your continued use of Seluna constitutes acceptance of the revised policy.',
        ),
      ],
    );
  }
}
