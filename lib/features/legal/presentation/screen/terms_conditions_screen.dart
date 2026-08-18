import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/legal/presentation/screen/legal_content_screen.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalContentScreen(
      appBarTitle: 'Terms & Conditions',
      headerIcon: Icons.description_outlined,
      headerTitle: 'Terms & Conditions',
      headerDescription:
          'By using Seluna, you agree to these terms. Please read them carefully — they govern your access and use of our platform.',
      sections: [
        LegalSection(
          title: 'Acceptance of Terms',
          body:
              'By creating an account or using any part of Seluna, you acknowledge that you have read, understood, and agree to be bound by these Terms & Conditions. If you do not agree, please do not use the platform.',
        ),
        LegalSection(
          title: 'Eligibility',
          body:
              'You must be at least 18 years old to create an account. By registering, you confirm that you meet this age requirement and that all information you provide is accurate and truthful.',
        ),
        LegalSection(
          title: 'Account Responsibility',
          body:
              'You are responsible for maintaining the confidentiality of your login credentials and for all activities that occur under your account. Notify us immediately if you suspect unauthorized access.',
        ),
        LegalSection(
          title: 'User Content',
          body:
              'You retain ownership of content you post. However, by posting on Seluna, you grant us a non-exclusive, royalty-free license to display, distribute, and promote your content within the platform.',
        ),
        LegalSection(
          title: 'Prohibited Conduct',
          body:
              'You may not use Seluna to engage in illegal activities, distribute malware, scrape data, impersonate others, or violate the rights of any third party. Violation may result in account suspension or termination.',
        ),
        LegalSection(
          title: 'Intellectual Property',
          body:
              'All branding, design elements, logos, and proprietary technology within Seluna are owned by us. You may not reproduce, modify, or distribute any part of the platform without prior written consent.',
        ),
        LegalSection(
          title: 'Limitation of Liability',
          body:
              'Seluna is provided "as is" without warranties of any kind. We are not liable for any damages arising from your use of the platform, including but not limited to loss of data, travel disruptions, or interpersonal conflicts.',
        ),
        LegalSection(
          title: 'Termination',
          body:
              'We reserve the right to suspend or terminate your account at any time for violations of these terms or community guidelines. You may also delete your account at any time through the Settings page.',
        ),
        LegalSection(
          title: 'Changes to Terms',
          body:
              'We may update these terms periodically. Continued use of Seluna after changes constitutes acceptance of the updated terms. We will notify you of significant changes via email or in-app notice.',
        ),
      ],
    );
  }
}
