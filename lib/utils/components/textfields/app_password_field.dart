import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/components/textfields/app_textfield.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_svgs.dart';

class AppPasswordField extends StatelessWidget {
  const AppPasswordField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    required this.isVisible,
    required this.onToggleVisibility,
    required this.appSizer,
    this.validator,
  });
  final String label;
  final String hintText;
  final TextEditingController controller;
  final bool isVisible;
  final VoidCallback onToggleVisibility;
  final AppSizer appSizer;
  final FormFieldValidator<String>? validator;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: label,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
          fontSize: appSizer.w(13),
        ),
        SizedBox(height: appSizer.h(5)),
        AppTextfield(
          validator: validator,
          hintText: hintText,
          obscureText: !isVisible,
          maxLines: 1,
          controller: controller,
          prefixIcon: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: appSizer.w(12),
              vertical: appSizer.h(12),
            ),
            child: SvgPicture.asset(
              AppSvgs.lockIcon,
              height: appSizer.h(20),
              width: appSizer.w(20),
              fit: BoxFit.scaleDown,
            ),
          ),
          suffixIcon: GestureDetector(
            onTap: onToggleVisibility,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: appSizer.w(12),
                vertical: appSizer.h(12),
              ),
              child: SvgPicture.asset(
                isVisible ? AppSvgs.eyeIcon : AppSvgs.eyeOffIcon,
                colorFilter: ColorFilter.mode(AppColors.grey1, BlendMode.srcIn),
                height: appSizer.h(20),
                width: appSizer.w(20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
