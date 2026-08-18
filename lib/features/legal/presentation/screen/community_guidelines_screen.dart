import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/legal/presentation/screen/legal_content_screen.dart';

class CommunityGuidelinesScreen extends StatelessWidget {
  const CommunityGuidelinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalContentScreen(
      appBarTitle: 'Community Guidelines',
      headerIcon: Icons.favorite_outline_rounded,
      headerTitle: 'Community Guidelines',
      headerDescription:
          'Seluna is a women\'s friendship, travel and community platform — not a dating app. These guidelines keep it safe, warm, and welcoming for every member.',
      sections: [
        LegalSection(
          title: 'Harassment',
          body:
              'Unwelcome, intimidating, or repeated contact toward another member is not allowed. If someone asks you to stop, stop — and report any continued unwanted attention.',
        ),
        LegalSection(
          title: 'Hate speech',
          body:
              'Content that attacks, degrades, or incites violence against people based on race, ethnicity, religion, sexual orientation, gender identity, disability, or nationality has no place here.',
        ),
        LegalSection(
          title: 'Sexual content',
          body:
              'Explicit or suggestive sexual content is prohibited. Seluna is a safe, respectful space — keep all photos, posts, and messages non-sexual.',
        ),
        LegalSection(
          title: 'No dating solicitation',
          body:
              'Seluna is a women\'s friendship, travel and community platform — not a dating app. Romantic or dating-oriented propositions toward other members are not permitted. Keep connections friendly and travel-focused.',
        ),
        LegalSection(
          title: 'Scams',
          body:
              'Deceptive schemes, requests for money, fake offers, or any attempt to defraud members will result in immediate removal and may be reported to authorities.',
        ),
        LegalSection(
          title: 'Impersonation',
          body:
              'Creating fake profiles or pretending to be someone else undermines trust. Use your real name and photos so others know who they\'re connecting with.',
        ),
        LegalSection(
          title: 'Spam & promotions',
          body:
              'Unsolicited advertising, MLM pitches, and repetitive self-promotion clutter the experience. Share recommendations genuinely — not for profit.',
        ),
        LegalSection(
          title: 'Respect privacy',
          body:
              'Do not share another member\'s personal information, photos, or conversations without their explicit consent. What happens in Seluna stays in Seluna.',
        ),
      ],
    );
  }
}
