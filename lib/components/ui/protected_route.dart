import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProtectedRoute extends StatefulWidget {
  const ProtectedRoute({
    super.key,
    required this.isAuthenticated,
    required this.loading,
    required this.child,
    this.loadingBuilder,
    this.fallbackBuilder,
    this.onUnauthenticated,
  });

  final bool isAuthenticated;
  final bool loading;
  final Widget child;
  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? fallbackBuilder;
  final VoidCallback? onUnauthenticated;

  @override
  State<ProtectedRoute> createState() => _ProtectedRouteState();
}

class _ProtectedRouteState extends State<ProtectedRoute> {
  bool _redirectScheduled = false;

  @override
  void didUpdateWidget(covariant ProtectedRoute oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAuthenticated) {
      _redirectScheduled = false;
    } else if (!widget.loading && !widget.isAuthenticated) {
      _redirectScheduled = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading) {
      return widget.loadingBuilder?.call(context) ?? _DefaultLoader();
    }

    if (!widget.isAuthenticated) {
      if (widget.onUnauthenticated != null && !_redirectScheduled) {
        _redirectScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onUnauthenticated!.call();
        });
      }
      return widget.fallbackBuilder?.call(context) ?? const _DefaultFallback();
    }

    return widget.child;
  }
}

class _DefaultLoader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 42,
        height: 42,
        child: CircularProgressIndicator(
          strokeWidth: 4,
          valueColor: AlwaysStoppedAnimation(Color(0xFF5EADAF)),
        ),
      ),
    );
  }
}

class _DefaultFallback extends StatelessWidget {
  const _DefaultFallback();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 36, color: Color(0xFF5EADAF)),
            const SizedBox(height: 16),
            Text(
              'You need to be signed in to continue.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1F2933),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
