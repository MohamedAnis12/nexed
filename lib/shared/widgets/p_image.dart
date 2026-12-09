import 'dart:math' as math;

import 'package:nexed/core/constants/constants.dart';
import 'package:material_ui/material_ui.dart';

class PImage extends StatelessWidget {
  final String imageName;
  final String? label;
  final Color? color;
  final double? height, width;
  final BoxFit fit;
  final bool assetImage, matchTextDirection;
  final bool flipRTL;
  final bool mirror;
  final Widget? placeHolder;
  const PImage(
    this.imageName, {
    super.key,
    this.color,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.label,
    this.assetImage = false,
    this.matchTextDirection = false,
    this.flipRTL = false,
    this.mirror = false,
    this.placeHolder,
  });

  /// Named glyphs used by the shared widgets; any other name is loaded from
  /// `assets/images/<name>.png`.
  static const _icons = <String, IconData>{
    'check': Icons.check_rounded,
    'close-medium': Icons.close_rounded,
    'close': Icons.close_rounded,
    'radio_unselected_icon': Icons.radio_button_unchecked,
    'arrow-down': Icons.keyboard_arrow_down_rounded,
    'arrow-left': Icons.arrow_back_rounded,
    'arrow-right': Icons.arrow_forward_rounded,
    'search': Icons.search_rounded,
    'eye': Icons.visibility_outlined,
    'eye-off': Icons.visibility_off_outlined,
  };

  @override
  Widget build(BuildContext context) {
    if (imageName.isEmpty) {
      return const SizedBox.shrink();
    }
    final icon = _icons[imageName];
    Widget imageWidget = icon != null
        ? Icon(icon, color: color, size: height ?? width, semanticLabel: label)
        : Image.asset(
            "assets/images/$imageName.png",
            color: color,
            fit: fit,
            height: height,
            width: width,
            semanticLabel: label,
            errorBuilder: (_, __, ___) =>
                placeHolder ?? SizedBox(height: height, width: width),
          );

    if (flipRTL && Directionality.of(context) == TextDirection.rtl) {
      imageWidget = Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationY(math.pi),
        child: imageWidget,
      );
    }

    if (mirror) {
      imageWidget = Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationX(math.pi),
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  /// Returns the image centred in a square [Container].
  Widget square({
    double size = 40,
    double imageSize = 24,
    Color? backgroundColor,
    double borderRadius = 8.0,
    bool enableShadows = true,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? Constants.white,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: enableShadows ? Constants.shadowXS : null,
      ),
      child: PImage(
        imageName,
        height: imageSize,
        width: imageSize,
        color: color,
        fit: fit,
        assetImage: assetImage,
        matchTextDirection: matchTextDirection,
        flipRTL: flipRTL,
        mirror: mirror,
        placeHolder: placeHolder,
        label: label,
      ),
    );
  }
}
