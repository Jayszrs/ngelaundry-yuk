import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.width = 230});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'LaundryUK',
      image: true,
      child: Image.asset(
        'assets/logo_full.png',
        width: width,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
