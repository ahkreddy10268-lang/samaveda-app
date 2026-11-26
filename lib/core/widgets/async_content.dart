import 'dart:io' show SocketException;

import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'brand_page.dart';

/// Loads [load] once and renders loading (Figma skeleton), offline, error
/// and data states. Retry reloads.
class AsyncContent<T> extends StatefulWidget {
  const AsyncContent({
    super.key,
    required this.load,
    required this.builder,
    this.skeletonCount = 2,
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final int skeletonCount;

  @override
  State<AsyncContent<T>> createState() => _AsyncContentState<T>();
}

class _AsyncContentState<T> extends State<AsyncContent<T>> {
  T? _data;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final T data = await widget.load();
      if (mounted) setState(() => _data = data);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Object? error = _error;
    if (error != null) {
      final bool offline = error is SocketException;
      return BrandEmptyState(
        icon: offline ? Icons.wifi_off_outlined : Icons.cloud_off_outlined,
        title: offline ? 'You are offline' : "Couldn't load this",
        message: offline
            ? 'Connect to the internet and try again.'
            : 'Something went wrong. Please try again.',
        actionLabel: 'Try Again',
        onAction: _load,
      );
    }
    if (_loading) {
      return Semantics(
        label: 'Loading',
        child: Column(
          children: <Widget>[
            for (int i = 0; i < widget.skeletonCount; i++)
              Container(
                height: 96,
                margin: const EdgeInsets.only(top: AppSpace.l),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
          ],
        ),
      );
    }
    return widget.builder(context, _data as T);
  }
}
