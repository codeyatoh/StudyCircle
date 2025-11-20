import 'package:flutter/material.dart';

import 'avatar.dart';

class AvatarUser {
  const AvatarUser({required this.id, required this.name, this.avatarUrl});

  final String id;
  final String name;
  final String? avatarUrl;
}

class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.users,
    this.maxDisplay = 3,
    this.size = AvatarSize.md,
    this.spacing = -12,
    this.extraBackground = const LinearGradient(
      colors: [Color(0xFF9CA3AF), Color(0xFF6B7280)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  });

  final List<AvatarUser> users;
  final int maxDisplay;
  final AvatarSize size;
  final double spacing;
  final Gradient extraBackground;

  @override
  Widget build(BuildContext context) {
    final displayed = users.take(maxDisplay).toList();
    final extraCount = users.length - displayed.length;
    final children = <Widget>[];

    for (var i = 0; i < displayed.length; i++) {
      final user = displayed[i];
      children.add(
        Positioned(
          left: i * (spacing.abs()),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Avatar(
              name: user.name,
              src: user.avatarUrl,
              size: size,
              gradientIndex: i,
            ),
          ),
        ),
      );
    }

    final stackWidth =
        (displayed.length - 1) * spacing.abs() + _dimensionFor(size);

    return SizedBox(
      width: stackWidth + (extraCount > 0 ? 28 : 0),
      height: _dimensionFor(size),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ...children,
          if (extraCount > 0)
            Positioned(
              left: displayed.length * spacing.abs(),
              child: Container(
                width: _dimensionFor(size),
                height: _dimensionFor(size),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: extraBackground,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$extraCount',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _dimensionFor(AvatarSize size) {
    switch (size) {
      case AvatarSize.xs:
        return 24;
      case AvatarSize.sm:
        return 32;
      case AvatarSize.md:
        return 40;
      case AvatarSize.lg:
        return 48;
      case AvatarSize.xl:
        return 64;
    }
  }
}
