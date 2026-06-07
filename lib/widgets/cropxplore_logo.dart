import 'package:flutter/material.dart';

class CropXploreLogo extends StatelessWidget {
  final double height;
  const CropXploreLogo({super.key, this.height = 80});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/cropxplore_logo.jpeg',
      height: height,
      fit: BoxFit.contain,
    );
  }
}