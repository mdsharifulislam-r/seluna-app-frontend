import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class FaqItem {
  final String question;
  final String answer;
  final RxBool isExpanded;

  FaqItem({
    required this.question,
    required this.answer,
    bool isExpanded = false,
  }) : isExpanded = isExpanded.obs;
}

class HelpSupportController extends BaseController {
  final RxList<FaqItem> faqList = <FaqItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadFAQs();
  }

  void _loadFAQs() {
    faqList.assignAll([
      FaqItem(
        question: 'How does matching work on Seluna?',
        answer: 'Seluna matches women travelling to the same destination around the same dates. You can filter deck matches by age, dates, interests, and languages.',
        isExpanded: true, // First one expanded by default as in mockup
      ),
      FaqItem(
        question: 'Is Seluna a dating app?',
        answer: 'No, Seluna is a safety-first community platform for solo female travelers to connect, find travel companions, share itineraries, and meet up in person.',
      ),
      FaqItem(
        question: 'How do I verify my account?',
        answer: 'You can verify your account by completing our verification photo check under Edit Profile. This gold checkmark helps keep our community safe and authentic.',
      ),
      FaqItem(
        question: 'How do I manage or cancel my subscription?',
        answer: 'You can manage your premium membership under Settings > Membership. Any cancellations will stop future renewals while maintaining premium access until the end of your billing cycle.',
      ),
      FaqItem(
        question: 'What should I do if I feel unsafe or spot inappropriate content?',
        answer: 'You can block or report any profile immediately from their details view. Our moderation team reviews reports 24/7 and takes action to maintain community safety.',
      ),
    ]);
  }

  void toggleFAQ(int index) {
    if (index >= 0 && index < faqList.length) {
      faqList[index].isExpanded.toggle();
    }
  }

  void contactSupport() {
    CommonSnackbar.showSuccess(
      title: "Contact Support",
      message: "Opening email support client... We reply within 24 hours.",
    );
  }
}
