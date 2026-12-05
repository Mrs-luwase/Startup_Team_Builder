import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'logo_mark.dart';

class BrandBar extends StatelessWidget {
  const BrandBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        LogoMark(size: 30),
        SizedBox(width: 10),
        Text(
          'Startup Team Builder',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
      ],
    );
  }
}