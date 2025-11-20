import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum ModalSize { sm, md, lg }

class Modal extends StatefulWidget {
  const Modal({
    super.key,
    required this.isOpen,
    required this.onClose,
    required this.child,
    this.title,
    this.size = ModalSize.md,
  });

  final bool isOpen;
  final VoidCallback onClose;
  final Widget child;
  final String? title;
  final ModalSize size;

  @override
  State<Modal> createState() => _ModalState();
}

class _ModalState extends State<Modal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 140),
      vsync: this,
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    if (widget.isOpen) {
      _controller.forward();
      _requestKeyboardFocus();
    }
  }

  @override
  void didUpdateWidget(covariant Modal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen && !oldWidget.isOpen) {
      _controller.forward();
      _requestKeyboardFocus();
    } else if (!widget.isOpen && oldWidget.isOpen) {
      _controller.reverse();
    }
  }

  void _requestKeyboardFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCompletelyClosed =
        !widget.isOpen && _controller.status == AnimationStatus.dismissed;
    if (isCompletelyClosed) {
      return const SizedBox.shrink();
    }

    final media = MediaQuery.of(context);
    final maxWidth = _widthFor(widget.size);
    final maxHeight = media.size.height * 0.9;

    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: _fade,
          child: GestureDetector(
            onTap: widget.onClose,
            child: Container(color: const Color(0x66000000)),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: maxHeight,
            ),
            child: KeyboardListener(
              focusNode: _focusNode,
              onKeyEvent: (event) {
                if (event.logicalKey == LogicalKeyboardKey.escape &&
                    event is KeyDownEvent) {
                  widget.onClose();
                }
              },
              child: ScaleTransition(
                scale: _scale,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Color(0xFFE5E7EB),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            if (widget.title != null)
                              Expanded(
                                child: Text(
                                  widget.title!,
                                  style: GoogleFonts.pacifico(
                                    fontSize: 22,
                                    color: const Color(0xFF111827),
                                  ),
                                ),
                              ),
                            IconButton(
                              onPressed: widget.onClose,
                              style: IconButton.styleFrom(
                                padding: const EdgeInsets.all(10),
                                foregroundColor: const Color(0xFF9CA3AF),
                              ),
                              icon: const Icon(LucideIcons.x, size: 18),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 24,
                          ),
                          child: widget.child,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  double _widthFor(ModalSize size) {
    switch (size) {
      case ModalSize.sm:
        return 420;
      case ModalSize.md:
        return 520;
      case ModalSize.lg:
        return 640;
    }
  }
}
