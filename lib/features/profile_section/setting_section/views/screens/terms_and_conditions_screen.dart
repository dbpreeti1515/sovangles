import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: AppText(
          text: 'Terms and Conditions',
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: sizer.w(16),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(sizer.w(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              AppText(
                text: 'Terms and Conditions',
                fontWeight: FontWeight.w700,
                color: AppColors.black,
                fontSize: sizer.w(24),
              ),

              SizedBox(height: sizer.h(8)),

              AppText(
                text:
                    'Last updated: ${DateTime.now().toString().split(' ')[0]}',
                fontWeight: FontWeight.w400,
                color: AppColors.grey1,
                fontSize: sizer.w(12),
              ),

              SizedBox(height: sizer.h(24)),

              // Content sections
              _buildSection(
                title: '1. Acceptance of Terms',
                content:
                    'By accessing and using the Sovangels application, you accept and agree to be bound by the terms and provision of this agreement.',
                sizer: sizer,
              ),

              _buildSection(
                title: '2. Use License',
                content:
                    'Permission is granted to temporarily download one copy of the materials on Sovangels for personal, non-commercial transitory viewing only.',
                sizer: sizer,
              ),

              _buildSection(
                title: '3. Disclaimer',
                content:
                    'The materials on Sovangels are provided on an "as is" basis. Sovangels makes no warranties, expressed or implied, and hereby disclaims and negates all other warranties.',
                sizer: sizer,
              ),

              _buildSection(
                title: '4. Limitations',
                content:
                    'In no event shall Sovangels or its suppliers be liable for any damages (including, without limitation, damages for loss of data or profit, or due to business interruption) arising out of the use or inability to use the materials on Sovangels.',
                sizer: sizer,
              ),

              _buildSection(
                title: '5. Accuracy of Materials',
                content:
                    'The materials appearing on Sovangels could include technical, typographical, or photographic errors. Sovangels does not warrant that any of the materials on its website are accurate, complete, or current.',
                sizer: sizer,
              ),

              _buildSection(
                title: '6. Links',
                content:
                    'Sovangels has not reviewed all of the sites linked to its website and is not responsible for the contents of any such linked site.',
                sizer: sizer,
              ),

              _buildSection(
                title: '7. Modifications',
                content:
                    'Sovangels may revise these terms of service for its website at any time without notice. By using this website, you are agreeing to be bound by the then current version of these terms of service.',
                sizer: sizer,
              ),

              _buildSection(
                title: '8. Governing Law',
                content:
                    'These terms and conditions are governed by and construed in accordance with the laws and you irrevocably submit to the exclusive jurisdiction of the courts in that state or location.',
                sizer: sizer,
              ),

              SizedBox(height: sizer.h(30)),

              // Contact Information
              Container(
                padding: EdgeInsets.all(sizer.w(16)),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(sizer.w(8)),
                  border: Border.all(color: AppColors.grey1.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      text: 'Contact Information',
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                      fontSize: sizer.w(16),
                    ),
                    SizedBox(height: sizer.h(8)),
                    AppText(
                      text:
                          'If you have any questions about these Terms and Conditions, please contact us at:',
                      fontWeight: FontWeight.w400,
                      color: AppColors.grey1,
                      fontSize: sizer.w(14),
                    ),
                    SizedBox(height: sizer.h(8)),
                    AppText(
                      text: 'Email: support@sovangel.com',
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                      fontSize: sizer.w(14),
                    ),
                  ],
                ),
              ),

              SizedBox(height: sizer.h(30)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String content,
    required AppSizer sizer,
  }) {
    return Column(
      
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: title,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
          fontSize: sizer.w(16),
        ),
        SizedBox(height: sizer.h(8)),
        AppText(
          text: content,
          fontWeight: FontWeight.w400,
          color: AppColors.grey1,
          fontSize: sizer.w(14),
        ),
        SizedBox(height: sizer.h(20)),
      ],
    );
  }
}
