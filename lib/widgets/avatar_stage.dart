import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

import '../models/avatar.dart';

/// A card showing one 3D character, its controls and its action picker.
class AvatarStage extends StatefulWidget {
  const AvatarStage({
    super.key,
    required this.kind,
    required this.action,
    required this.onAction,
    this.showHint = true,
  });

  /// Set to false in widget tests, where the WebView-based viewer can't run.
  static bool render3D = true;

  final AvatarKind kind;
  final AvatarAction action;
  final ValueChanged<AvatarAction> onAction;
  final bool showHint;

  @override
  State<AvatarStage> createState() => _AvatarStageState();
}

class _AvatarStageState extends State<AvatarStage> {
  final _controller = Flutter3DController();
  double _progress = 0;
  bool _loaded = false;
  bool _playing = false;
  String? _error;

  // Bumped to force the viewer to rebuild after an error.
  int _reloadToken = 0;

  @override
  void didUpdateWidget(covariant AvatarStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.action != widget.action) {
      setState(() {
        _loaded = false;
        _playing = false;
        _progress = 0;
        _error = null;
      });
    }
  }

  void _onLoad(String _) {
    if (!mounted) return;
    setState(() {
      _loaded = true;
      _error = null;
    });
    _play();
  }

  void _play() {
    try {
      // Each model contains a single Mixamo clip, so play the default one.
      _controller.playAnimation();
      setState(() => _playing = true);
    } catch (_) {
      // Model not ready yet; onLoad will start it.
    }
  }

  void _pause() {
    try {
      _controller.pauseAnimation();
      setState(() => _playing = false);
    } catch (_) {}
  }

  void _resetView() {
    try {
      _controller.resetCameraOrbit();
      _controller.resetCameraTarget();
    } catch (_) {}
  }

  void _retry() {
    setState(() {
      _error = null;
      _progress = 0;
      _reloadToken++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final src = widget.action.assetFor(widget.kind);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header: name, current action and playback controls.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(widget.kind.icon,
                      color: scheme.onPrimaryContainer, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${widget.kind.label} avatar',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        _error != null
                            ? 'Couldn\'t load model'
                            : !_loaded
                                ? 'Loading ${widget.action.label.toLowerCase()}…'
                                : _playing
                                    ? 'Playing · ${widget.action.label}'
                                    : 'Paused · ${widget.action.label}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: _playing ? 'Pause' : 'Play',
                  onPressed: _loaded ? (_playing ? _pause : _play) : null,
                  icon: Icon(_playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded),
                ),
                IconButton(
                  tooltip: 'Reset camera',
                  onPressed: _loaded ? _resetView : null,
                  icon: const Icon(Icons.center_focus_strong_rounded),
                ),
                IconButton(
                  tooltip: 'Back to idle',
                  onPressed: widget.action == AvatarAction.standing
                      ? null
                      : () => widget.onAction(AvatarAction.standing),
                  icon: const Icon(Icons.restart_alt_rounded),
                ),
              ],
            ),
          ),

          // The 3D stage.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, 0.4),
                      radius: 1.1,
                      colors: [
                        scheme.primaryContainer.withValues(alpha: 0.55),
                        scheme.surfaceContainerHighest,
                      ],
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (AvatarStage.render3D)
                        Flutter3DViewer(
                          key: ValueKey('$src#$_reloadToken'),
                          controller: _controller,
                          src: src,
                          enableTouch: true,
                          progressBarColor: Colors.transparent,
                          onProgress: (p) {
                            if (mounted) setState(() => _progress = p);
                          },
                          onLoad: _onLoad,
                          onError: (e) {
                            debugPrint('${widget.kind.label} model error: $e');
                            if (mounted) setState(() => _error = e);
                          },
                        )
                      else
                        Center(
                          child: Icon(widget.kind.icon,
                              size: 96, color: scheme.primary),
                        ),
                      if (!_loaded && _error == null && AvatarStage.render3D)
                        _LoadingOverlay(progress: _progress),
                      if (_error != null) _ErrorOverlay(onRetry: _retry),
                      if (widget.showHint && _loaded)
                        const Positioned(
                          left: 0,
                          right: 0,
                          bottom: 10,
                          child: IgnorePointer(child: _GestureHint()),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Action picker.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Row(
              children: [
                for (final a in AvatarAction.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(a.icon, size: 18),
                      label: Text(a.label),
                      selected: a == widget.action,
                      showCheckmark: false,
                      onSelected: (_) => widget.onAction(a),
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

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                value: progress > 0 && progress < 1 ? progress : null,
                strokeWidth: 3.5,
                strokeCap: StrokeCap.round,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              progress > 0 ? '${(progress * 100).round()}%' : 'Preparing…',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorOverlay extends StatelessWidget {
  const _ErrorOverlay({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 40, color: scheme.error),
            const SizedBox(height: 8),
            const Text('This model failed to load.'),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GestureHint extends StatelessWidget {
  const _GestureHint();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_rounded,
                  size: 16, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Text('Drag to rotate · pinch to zoom',
                  style: TextStyle(
                      fontSize: 12, color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}
