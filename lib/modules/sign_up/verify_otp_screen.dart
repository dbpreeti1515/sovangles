import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/app_svgs.dart';
import 'package:sovangels/core/utils/app_text.dart';

class VerifyOtpScreen extends StatelessWidget {
  const VerifyOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: GestureDetector(
          onTap: () {
            context.pop();
          },
          child: SvgPicture.asset(AppSvgs.arrow_left),
        ),
      ),
      body: Center(child: AppText(text: 'text')),
    );
  }
}
