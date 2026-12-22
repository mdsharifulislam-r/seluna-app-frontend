import 'dart:async';

import 'package:flutter/material.dart';
import 'package:travel_seluna_app/core/network/api_activity.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

/// Shows a spinner over any screen while data is being loaded or saved. It
/// waits a moment first so quick requests do not flash, and it never blocks
/// taps, so a slow server cannot trap the user.
class GlobalLoader extends StatefulWidget {
  const GlobalLoader({super.key, required this.child});

  static const Duration delay = Duration(milliseconds: 250);

  final Widget child;

  @override
  State<GlobalLoader> createState() => _GlobalLoaderState();
}

class _GlobalLoaderState extends State<GlobalLoader> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    ApiActivity.pending.addListener(_update);
    _update();
  }

  @override
  void dispose() {
    ApiActivity.pending.removeListener(_update);
    _timer?.cancel();
    super.dispose();
  }

  void _update() {
    if (ApiActivity.pending.value > 0) {
      _timer ??= Timer(GlobalLoader.delay, () {
        if (mounted) setState(() => _visible = true);
      });
    } else {
      _timer?.cancel();
      _timer = null;
      if (_visible) setState(() => _visible = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return Stack(
      children: [
        widget.child,
        if (_visible)
          Positioned.fill(
            child: IgnorePointer(
              child: ColoredBox(
                color: c.surface.withValues(alpha: 0.4),
                child: Center(
                  child: Material(
                    color: c.surface,
                    elevation: 6,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                          strokeWidth: 3.5,
                          color: c.primary,
                          semanticsLabel: 'Loading',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
