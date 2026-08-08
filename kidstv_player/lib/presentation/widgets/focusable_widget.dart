import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

/// Widget wrapper untuk elemen yang bisa difokuskan via D-pad remote TV.
/// Menampilkan border kuning + scale + glow saat focused.
class FocusableWidget extends StatefulWidget {
  final Widget child;
  final FocusNode? focusNode;
  final bool autoFocus;
  final VoidCallback? onEnter;
  final VoidCallback? onFocused;
  final VoidCallback? onUnfocused;
  final KeyEventResult Function(FocusNode, KeyEvent)? onKeyEvent;
  final double borderRadius;
  final double focusScale;
  final Color focusColor;
  final bool showFocusBorder;

  const FocusableWidget({
    super.key,
    required this.child,
    this.focusNode,
    this.autoFocus = false,
    this.onEnter,
    this.onFocused,
    this.onUnfocused,
    this.onKeyEvent,
    this.borderRadius = AppDimensions.radiusLG,
    this.focusScale = AppDimensions.focusScaleSelected,
    this.focusColor = AppColors.focusBorder,
    this.showFocusBorder = true,
  });

  @override
  State<FocusableWidget> createState() => _FocusableWidgetState();
}

class _FocusableWidgetState extends State<FocusableWidget>
    with SingleTickerProviderStateMixin {
  late FocusNode _focusNode;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();

    _controller = AnimationController(
      duration: AppDimensions.animFast,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: AppDimensions.focusScaleNormal,
      end: widget.focusScale,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    final focused = _focusNode.hasFocus;
    if (focused == _isFocused) return;

    setState(() => _isFocused = focused);

    if (focused) {
      _controller.forward();
      widget.onFocused?.call();
    } else {
      _controller.reverse();
      widget.onUnfocused?.call();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    // Custom key handler dulu
    if (widget.onKeyEvent != null) {
      final result = widget.onKeyEvent!(node, event);
      if (result == KeyEventResult.handled) return result;
    }

    // Handle Enter/Select/OK
    if (event is KeyDownEvent) {
      final key = event.logicalKey;
      if (key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.select ||
          key == LogicalKeyboardKey.space ||
          key == LogicalKeyboardKey.gameButtonA) {
        widget.onEnter?.call();
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: widget.autoFocus,
      onKeyEvent: _handleKeyEvent,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedContainer(
              duration: AppDimensions.animFast,
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: widget.showFocusBorder && _isFocused
                    ? Border.all(
                        color: widget.focusColor,
                        width: AppDimensions.focusBorderWidth,
                      )
                    : Border.all(
                        color: Colors.transparent,
                        width: AppDimensions.focusBorderWidth,
                      ),
                boxShadow: _isFocused
                    ? [
                        const BoxShadow(
                          color: AppColors.focusGlow,
                          blurRadius: AppDimensions.focusGlowBlur,
                          spreadRadius: AppDimensions.focusGlowSpread,
                        ),
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  widget.borderRadius > AppDimensions.focusBorderWidth
                      ? widget.borderRadius - AppDimensions.focusBorderWidth
                      : 0,
                ),
                child: child,
              ),
            ),
          );
        },
        child: GestureDetector(
          onTap: () {
            _focusNode.requestFocus();
            widget.onEnter?.call();
          },
          child: widget.child,
        ),
      ),
    );
  }
}
