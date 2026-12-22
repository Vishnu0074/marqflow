import 'dart:async';

import 'package:flutter/material.dart';

import 'marqflow_config.dart';
import 'marqflow_controller.dart';
import 'marqflow_language.dart';

/// A lightweight marquee that scrolls overflowing content horizontally.
///
/// Give Marqflow a bounded width, for example with a [SizedBox] or [Expanded].
/// The [child] parameter remains a [Widget], so text and composed widgets are
/// supported.
///
/// Set [MarqflowConfig.loop] to enable repeated scrolling. [MarqflowConfig.count]
/// controls the number of complete passes: zero repeats indefinitely, while a
/// positive value stops after that many passes.
///
/// Example:
/// ```dart
/// Marqflow(
///   config: const MarqflowConfig(loop: true, count: 0),
///   child: const Text('A title that may not fit', maxLines: 1),
/// )
/// ```
class Marqflow extends StatefulWidget {
  /// Creates an automatically scrolling widget.
  const Marqflow({
    super.key,
    required this.child,
    this.config = const MarqflowConfig(),
    this.language = const MarqflowLanguage(),
    this.controller,
    this.alignment = Alignment.center,
    this.restartKey,
    this.pauseOnPointerHover = false,
  });

  /// Content to display and scroll.
  final Widget child;

  /// Animation behavior.
  final MarqflowConfig config;

  /// Optional locale-based animation filter.
  final MarqflowLanguage language;

  /// Optional controller for imperative start, pause, resume, and stop.
  final MarqflowController? controller;

  /// Alignment of content when it does not overflow.
  final AlignmentGeometry alignment;

  /// Change this value to explicitly restart animation after child data changes.
  final Object? restartKey;

  /// Whether pointer hover pauses animation on supported pointer platforms.
  final bool pauseOnPointerHover;

  @override
  State<Marqflow> createState() => _MarqflowState();
}

class _MarqflowState extends State<Marqflow> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _childKey = GlobalKey();
  Timer? _delayTimer;
  Timer? _pauseTimer;
  int _session = 0;
  int _completedRounds = 0;
  bool _disposed = false;
  bool _paused = false;
  bool _stopped = false;
  bool _hasOverflow = false;
  bool _measureScheduled = false;
  late bool _autoStartPending = widget.config.autoStart;

  @override
  void initState() {
    super.initState();
    _attachController();
    _scheduleAfterLayout();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleAfterLayout();
  }

  @override
  void didUpdateWidget(covariant Marqflow oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach();
      _attachController();
    }

    if (oldWidget.child != widget.child ||
        oldWidget.config != widget.config ||
        oldWidget.language != widget.language ||
        oldWidget.restartKey != widget.restartKey ||
        oldWidget.alignment != widget.alignment ||
        oldWidget.pauseOnPointerHover != widget.pauseOnPointerHover) {
      _stopped = false;
      _completedRounds = 0;
      _autoStartPending = widget.config.autoStart;
      _scheduleAfterLayout();
    }
  }

  void _attachController() {
    widget.controller?.attach(
      start: _start,
      pause: _pause,
      resume: _resume,
      stop: _stop,
    );
  }

  bool get _languageAllows {
    final code = Localizations.maybeLocaleOf(context)?.languageCode;
    return widget.language.allows(code);
  }

  void _scheduleAfterLayout() {
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (mounted) _measureAndSchedule();
    });
  }

  void _measureAndSchedule() {
    if (!mounted || _disposed) return;

    _invalidateSession();

    if (!_languageAllows || _stopped) {
      _hasOverflow = false;
      return;
    }

    if (!_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_disposed) _measureAndSchedule();
      });
      return;
    }

    final position = _scrollController.position;
    final viewportWidth = position.viewportDimension;
    final childBox =
        _childKey.currentContext?.findRenderObject() as RenderBox?;
    final childWidth = (childBox != null && childBox.hasSize)
        ? childBox.size.width
        : position.maxScrollExtent + viewportWidth;
    final hasOverflow = childWidth - viewportWidth > 0.5;

    if (hasOverflow != _hasOverflow) {
      setState(() {
        _hasOverflow = hasOverflow;
      });
      _scheduleAfterLayout();
      return;
    }

    if (position.hasPixels) {
      position.jumpTo(
        widget.config.direction == MarqflowDirection.left
            ? 0
            : position.maxScrollExtent,
      );
    }

    if (!_hasOverflow || !_autoStartPending || _paused) return;

    _completedRounds = 0;
    _autoStartPending = false;
    _scheduleStart();
  }

  void _scheduleStart() {
    final session = _session;
    _delayTimer?.cancel();
    _delayTimer = Timer(widget.config.startDelay, () {
      if (!mounted || session != _session || _paused || _stopped) return;
      _runRound(session);
    });
  }

  bool get _shouldLoop =>
      widget.config.loop && widget.config.repeat && widget.config.count != 1;

  bool get _canRunAnotherRound {
    if (!_shouldLoop) return false;
    final count = widget.config.count;
    return count == 0 || _completedRounds < count;
  }

  double _measureCycleExtent(ScrollPosition position) {
    final childBox =
        _childKey.currentContext?.findRenderObject() as RenderBox?;
    if (childBox != null && childBox.hasSize) {
      return childBox.size.width + widget.config.gap;
    }
    final totalWidth = position.maxScrollExtent + position.viewportDimension;
    return (totalWidth + widget.config.gap) / 2;
  }

  Future<void> _runRound(int session) async {
    if (!mounted ||
        !_scrollController.hasClients ||
        session != _session ||
        _paused ||
        _stopped) {
      return;
    }

    final position = _scrollController.position;
    final double target;
    if (_shouldLoop) {
      final cycleExtent = _measureCycleExtent(position);
      target = widget.config.direction == MarqflowDirection.left
          ? cycleExtent.clamp(0.0, position.maxScrollExtent)
          : (position.maxScrollExtent - cycleExtent)
              .clamp(0.0, position.maxScrollExtent);
    } else {
      target = widget.config.direction == MarqflowDirection.left
          ? position.maxScrollExtent
          : 0.0;
    }
    final distance = (target - position.pixels).abs();

    if (distance > 0.5) {
      final duration = Duration(
        microseconds: (distance / widget.config.velocity * 1000000).round(),
      );

      try {
        await _scrollController.animateTo(
          target,
          duration: duration,
          curve: widget.config.curve,
        );
      } on TickerCanceled {
        return;
      } catch (_) {
        // The ScrollPosition may detach during route removal or tree updates.
        return;
      }
    }

    if (!mounted ||
        session != _session ||
        _paused ||
        _stopped ||
        !_scrollController.hasClients) {
      return;
    }

    _completedRounds++;

    // A non-looping marquee, or a finite marquee that reached its count,
    // remains at the edge instead of jumping back to the starting position.
    if (!_canRunAnotherRound) return;

    void resetAndContinue() {
      if (!mounted ||
          session != _session ||
          !_scrollController.hasClients ||
          _paused ||
          _stopped) {
        return;
      }

      final resetOffset = widget.config.direction == MarqflowDirection.left
          ? 0.0
          : _scrollController.position.maxScrollExtent;
      _scrollController.jumpTo(resetOffset);
      _runRound(session);
    }

    _pauseTimer?.cancel();
    if (widget.config.pauseAfterRound == Duration.zero) {
      resetAndContinue();
      return;
    }
    _pauseTimer = Timer(widget.config.pauseAfterRound, resetAndContinue);
  }

  void _invalidateSession() {
    _session++;
    _delayTimer?.cancel();
    _pauseTimer?.cancel();
    if (_scrollController.hasClients) {
      _scrollController.position.hold(() {});
    }
  }

  void _start() {
    if (!mounted || !_languageAllows) return;
    _stopped = false;
    _paused = false;
    _completedRounds = 0;
    _autoStartPending = true;
    _scheduleAfterLayout();
  }

  void _pause() {
    if (_paused) return;
    _paused = true;
    _session++;
    _delayTimer?.cancel();
    _pauseTimer?.cancel();
    if (_scrollController.hasClients) {
      _scrollController.position.hold(() {});
    }
  }

  void _resume() {
    if (!_paused) return;
    _paused = false;
    if (_hasOverflow && !_stopped) {
      _scheduleStart();
    }
  }

  void _stop() {
    _stopped = true;
    _paused = false;
    _session++;
    _delayTimer?.cancel();
    _pauseTimer?.cancel();
    if (_scrollController.hasClients) {
      final position = _scrollController.position;
      _scrollController.jumpTo(
        widget.config.direction == MarqflowDirection.left
            ? 0
            : position.maxScrollExtent,
      );
    }
  }

  void _handleHover(bool hovering) {
    if (hovering) {
      _pause();
    } else {
      _resume();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _session++;
    _delayTimer?.cancel();
    _pauseTimer?.cancel();
    widget.controller?.detach();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = widget.config.textWidthInCharacters == null
        ? null
        : widget.config.textWidthInCharacters! *
            ((widget.child is Text
                    ? ((widget.child as Text).style?.fontSize ??
                        DefaultTextStyle.of(context).style.fontSize ??
                        14)
                    : 14) *
                0.6);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final width = maxWidth == null
            ? availableWidth
            : availableWidth.isFinite
                ? maxWidth.clamp(0.0, availableWidth).toDouble()
                : maxWidth;

        final singleChild = Align(
          key: _childKey,
          alignment: widget.alignment,
          widthFactor: 1,
          child: widget.child,
        );

        final scrollContent = (_hasOverflow && _shouldLoop)
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  singleChild,
                  SizedBox(width: widget.config.gap),
                  ExcludeSemantics(
                    child: Align(
                      alignment: widget.alignment,
                      widthFactor: 1,
                      child: widget.child,
                    ),
                  ),
                ],
              )
            : width.isFinite
                ? ConstrainedBox(
                    constraints: BoxConstraints(minWidth: width),
                    child: Align(
                      alignment: widget.alignment,
                      child: singleChild,
                    ),
                  )
                : singleChild;

        final child = SizedBox(
          width: width.isFinite ? width : null,
          child: ClipRect(
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: scrollContent,
            ),
          ),
        );

        return widget.pauseOnPointerHover
            ? MouseRegion(
                onEnter: (_) => _handleHover(true),
                onExit: (_) => _handleHover(false),
                child: child,
              )
            : child;
      },
    );
  }
}
