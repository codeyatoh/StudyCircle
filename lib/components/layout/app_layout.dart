import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bottom_nav.dart';

// React exact colors based on the component
const Color _backgroundColor = Color(0xFFF3F4F6); // bg-background (gray-100)
const Color _headerBackground = Color(0xFFFFFFFF); // bg-white
const Color _textPrimary = Color(0xFF111827); // text-text-primary (gray-900)
const Color _shadowColor = Color(0x0F000000); // shadow-soft

class AppLayout extends StatelessWidget {
  const AppLayout({
    super.key,
    required this.child,
    this.title,
    this.showHeader = true,
    this.currentRoute = '/home',
    this.onRouteSelected,
    this.overlays = const [],
    this.scrollable = true,
    this.showBottomNav = true,
  });

  final Widget child;
  final String? title;
  final bool showHeader;
  final String currentRoute;
  final ValueChanged<String>? onRouteSelected;
  final List<Widget> overlays;
  final bool scrollable;
  final bool showBottomNav;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Stack(
        children: [
          // Main layout with header and content
          // React: flex flex-col min-h-screen bg-background
          Column(
            children: [
              // Header - React: sticky top-0 z-10
              if (showHeader && title != null)
                Container(
                  decoration: const BoxDecoration(
                    color: _headerBackground,
                    boxShadow: [
                      BoxShadow(
                        color: _shadowColor,
                        blurRadius: 10,
                        offset: Offset(0, 2),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(
                          maxWidth: 512,
                        ), // max-w-lg
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20, // px-5
                          vertical: 20, // py-5
                        ),
                        child: Text(
                          title!,
                          style: GoogleFonts.poppins(
                            fontSize: 24, // text-2xl
                            fontWeight: FontWeight.w800, // font-extrabold
                            color: _textPrimary,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Main content - React: flex-1 max-w-lg mx-auto w-full px-5 py-6 pb-24
              Expanded(
                child: scrollable
                    ? SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SafeArea(
                          top: false,
                          child: _ConstrainedContent(
                            child: child,
                            showBottomNav: showBottomNav,
                          ),
                        ),
                      )
                    : SafeArea(
                        top: false,
                        child: _ConstrainedContent(
                          child: child,
                          showBottomNav: showBottomNav,
                        ),
                      ),
              ),
            ],
          ),

          // Bottom navigation - React: fixed bottom-0 left-0 right-0 z-20
          if (showBottomNav)
            BottomNav(
              currentRoute: currentRoute,
              onRouteSelected: onRouteSelected,
            ),
          ...overlays,
        ],
      ),
    );
  }
}

class _ConstrainedContent extends StatelessWidget {
  const _ConstrainedContent({required this.child, this.showBottomNav = true});

  final Widget child;
  final bool showBottomNav;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 512),
        width: double.infinity,
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: showBottomNav ? 96 : 24,
        ),
        child: child,
      ),
    );
  }
}
