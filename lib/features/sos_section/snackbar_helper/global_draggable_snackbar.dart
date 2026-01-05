import 'package:flutter/material.dart';

class GlobalDraggableSnackBar {
  static OverlayEntry? _overlayEntry;

  // Optional: keep X, reset Y
  static double _lastX = 20;

  static void show({required NavigatorState navigator, required Widget child}) {
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        final screenSize = MediaQuery.sizeOf(context);
        final padding = MediaQuery.paddingOf(context);

        // 👇 Always start near bottom
        final initialPosition = Offset(
          _lastX,
          screenSize.height - padding.bottom - 140, // bottom offset
        );

        return _DraggableSnackBarWrapper(
          initialPosition: initialPosition,
          onPositionChanged: (offset) {
            _lastX = offset.dx; // keep X only
          },
          onDismiss: dismiss,
          child: child,
        );
      },
    );

    navigator.overlay?.insert(_overlayEntry!);
  }

  static void dismiss() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

class _DraggableSnackBarWrapper extends StatefulWidget {
  final Widget child;
  final Offset initialPosition;
  final ValueChanged<Offset> onPositionChanged;
  final VoidCallback onDismiss;

  const _DraggableSnackBarWrapper({
    required this.child,
    required this.initialPosition,
    required this.onPositionChanged,
    required this.onDismiss,
  });

  @override
  State<_DraggableSnackBarWrapper> createState() =>
      _DraggableSnackBarWrapperState();
}

class _DraggableSnackBarWrapperState extends State<_DraggableSnackBarWrapper> {
  late Offset position;
  Size snackBarSize = Size.zero;

  @override
  void initState() {
    super.initState();
    position = widget.initialPosition;
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);

    return Positioned(
      left: position.dx,
      top: position.dy,
      child: MeasureSize(
        onChange: (size) => snackBarSize = size,
        child: GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              final newX = position.dx + details.delta.dx;
              final newY = position.dy + details.delta.dy;

              // ✅ Clamp horizontally
              final clampedX = newX.clamp(
                8.0,
                screenSize.width - snackBarSize.width - 8.0,
              );

              // ✅ Clamp vertically (safe area aware)
              final clampedY = newY.clamp(
                padding.top + 8.0,
                screenSize.height - snackBarSize.height - padding.bottom - 8.0,
              );

              position = Offset(clampedX, clampedY);
            });

            widget.onPositionChanged(position);
          },
          
          // onPanEnd: (_) {
          //   // Optional: swipe-up dismiss
          //   if (position.dy <= padding.top + 20) {
          //     widget.onDismiss();
          //   }
          // },
          child: Material(
            color: Colors.transparent,
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class MeasureSize extends StatefulWidget {
  final Widget child;
  final ValueChanged<Size> onChange;

  const MeasureSize({super.key, required this.child, required this.onChange});

  @override
  State<MeasureSize> createState() => _MeasureSizeState();
}

class _MeasureSizeState extends State<MeasureSize> {
  Size? oldSize;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final newSize = context.size;
      if (newSize != null && newSize != oldSize) {
        oldSize = newSize;
        widget.onChange(newSize);
      }
    });

    return widget.child;
  }
}
