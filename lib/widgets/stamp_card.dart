import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class StampCard extends StatefulWidget {
  final String imageUrl;
  final String iconUrl;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const StampCard({
    super.key,
    required this.imageUrl,
    required this.iconUrl,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<StampCard> createState() => _StampCardState();
}

class _StampCardState extends State<StampCard> with SingleTickerProviderStateMixin {
  late AnimationController _scaleAnimationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _scaleAnimationController, curve: Curves.easeOutBack),
    );

    if (widget.isSelected) {
      _scaleAnimationController.forward();
    }
  }

  @override
  void didUpdateWidget(StampCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _scaleAnimationController.forward();
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _scaleAnimationController.reverse();
    }
  }

  @override
  void dispose() {
    _scaleAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: 160,
          height: 180,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: widget.isSelected
                    ? const Color(0xFF6C63FF).withOpacity(0.4)
                    : Colors.black.withOpacity(0.3),
                blurRadius: widget.isSelected ? 20 : 10,
                spreadRadius: widget.isSelected ? 2 : 0,
              ),
            ],
          ),
          child: Transform.rotate(
            angle: 0.05, // Small tilt to the right (~2.8 degrees)
            child: Stack(
              children: [
                // Main stamp card with serrated edges and image background
                CustomPaint(
                  painter: StampEdgePainter(
                    isSelected: widget.isSelected,
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    child: ClipPath(
                      clipper: StampClipper(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          color: const Color(0xFF222222),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Image with grayscale filter when unselected
                            CachedNetworkImage(
                              imageUrl: widget.imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      const Color(0xFF444444),
                                      const Color(0xFF666666),
                                    ],
                                  ),
                                ),
                                child: const Center(
                                  child: SizedBox(
                                    width: 30,
                                    height: 30,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation(Color(0xFF6C63FF)),
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      const Color(0xFF444444),
                                      const Color(0xFF666666),
                                    ],
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                    size: 40,
                                  ),
                                ),
                              ),
                              color: widget.isSelected ? null : Colors.grey[600],
                              colorBlendMode: widget.isSelected ? BlendMode.multiply : BlendMode.saturation,
                            ),
                            
                            // Overlay gradient for better text visibility
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.4),
                                    Colors.black.withOpacity(0.7),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Selection indicator with check circle - Animated entrance
                if (widget.isSelected)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6C63FF).withOpacity(0.6),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom clipper for stamp serrated edges
class StampClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    const notchSize = 8.0;
    const notchCount = 8;
    
    // Top edge with notches
    path.moveTo(0, notchSize);
    for (int i = 0; i < notchCount; i++) {
      final x = (size.width / notchCount) * i;
      path.lineTo(x + size.width / notchCount / 2, 0);
      path.lineTo(x + size.width / notchCount, notchSize);
    }
    
    // Right edge with notches
    final rightNotchCount = (size.height / (size.width / notchCount)).round();
    for (int i = 0; i < rightNotchCount; i++) {
      final y = notchSize + (size.height - notchSize * 2) / rightNotchCount * i;
      path.lineTo(size.width, y + (size.height - notchSize * 2) / rightNotchCount / 2);
      path.lineTo(size.width - notchSize, y + (size.height - notchSize * 2) / rightNotchCount);
    }
    
    // Bottom edge with notches
    path.lineTo(size.width - notchSize, size.height - notchSize);
    for (int i = notchCount - 1; i >= 0; i--) {
      final x = (size.width / notchCount) * i;
      path.lineTo(x + size.width / notchCount / 2, size.height);
      path.lineTo(x, size.height - notchSize);
    }
    
    // Left edge with notches
    for (int i = rightNotchCount - 1; i >= 0; i--) {
      final y = notchSize + (size.height - notchSize * 2) / rightNotchCount * i;
      path.lineTo(0, y + (size.height - notchSize * 2) / rightNotchCount / 2);
      path.lineTo(notchSize, y);
    }
    
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// Custom painter for stamp border
class StampEdgePainter extends CustomPainter {
  final bool isSelected;

  StampEdgePainter({required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isSelected ? const Color(0xFF6C63FF) : Colors.grey.shade400
      ..strokeWidth = isSelected ? 3 : 2
      ..style = PaintingStyle.stroke;

    const notchSize = 8.0;
    const notchCount = 8;
    final path = Path();

    // Draw perforated border
    path.moveTo(4, notchSize + 4);
    for (int i = 0; i < notchCount; i++) {
      final x = 4 + ((size.width - 8) / notchCount) * i;
      path.lineTo(x + (size.width - 8) / notchCount / 2, 4);
      path.lineTo(x + (size.width - 8) / notchCount, notchSize + 4);
    }

    final rightNotchCount = ((size.height - 8) / ((size.width - 8) / notchCount)).round();
    for (int i = 0; i < rightNotchCount; i++) {
      final y = notchSize + 4 + (size.height - notchSize * 2 - 8) / rightNotchCount * i;
      path.lineTo(size.width - 4, y + (size.height - notchSize * 2 - 8) / rightNotchCount / 2);
      path.lineTo(size.width - notchSize - 4, y + (size.height - notchSize * 2 - 8) / rightNotchCount);
    }

    path.lineTo(size.width - notchSize - 4, size.height - notchSize - 4);
    for (int i = notchCount - 1; i >= 0; i--) {
      final x = 4 + ((size.width - 8) / notchCount) * i;
      path.lineTo(x + (size.width - 8) / notchCount / 2, size.height - 4);
      path.lineTo(x, size.height - notchSize - 4);
    }

    for (int i = rightNotchCount - 1; i >= 0; i--) {
      final y = notchSize + 4 + (size.height - notchSize * 2 - 8) / rightNotchCount * i;
      path.lineTo(4, y + (size.height - notchSize * 2 - 8) / rightNotchCount / 2);
      path.lineTo(notchSize + 4, y);
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(StampEdgePainter oldDelegate) {
    return oldDelegate.isSelected != isSelected;
  }
}
