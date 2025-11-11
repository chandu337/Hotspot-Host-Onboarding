import 'package:flutter/material.dart';

class BackgroundImage extends StatelessWidget {
  final Widget child;
  const BackgroundImage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image with light overlay
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const NetworkImage(
                'https://encrypted-tbn2.gstatic.com/images?q=tbn:ANd9GcRMlRIULuN3FAKdR99_5cgXUaYdMhVusesI4kTnrcg43aloKsX6',
              ),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.2),
                BlendMode.darken,
              ),
            ),
          ),
        ),
        // Child content on top
        child,
      ],
    );
  }
}
