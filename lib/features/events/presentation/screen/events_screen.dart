import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/events/presentation/controller/events_controller.dart';
import 'package:travel_seluna_app/features/events/presentation/widgets/event_card.dart';
import 'package:travel_seluna_app/features/events/presentation/widgets/events_category_filters.dart';
import 'package:travel_seluna_app/features/events/presentation/widgets/events_header.dart';
import 'package:travel_seluna_app/features/events/presentation/widgets/events_main_tabs.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';

class EventsScreen extends GetView<EventsController> {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MainBackground(
      showAppBar: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          30.height,
          const EventsHeader(),
          const EventsMainTabs(),
          const EventsCategoryFilters(),
          Expanded(
            child: Obx(() {
              final events = controller.filteredEvents;
              if (events.isEmpty) {
                return Center(
                  child: CommonText(
                    'No events here yet. Check another tab or create one.',
                    textAlign: TextAlign.center,
                    color: context.appColors.textSecondary,
                  ),
                );
              }
              return ListView.separated(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 100.h),
                itemCount: events.length,
                physics: const BouncingScrollPhysics(),
                separatorBuilder: (context, index) => SizedBox(height: 16.h),
                itemBuilder: (context, index) => EventCard(event: events[index]),
              );
            }),
          ),
        ],
      ),
    );
  }
}
