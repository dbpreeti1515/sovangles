import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/components/text/app_text.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          text: 'Privacy Policy',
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
                text: 'Privacy Policy',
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

              // Introduction
              AppText(
                text:
                    'At Sovangels, we are committed to protecting your privacy and ensuring the security of your personal information. This Privacy Policy explains how we collect, use, and safeguard your data when you use our application.',
                fontWeight: FontWeight.w400,
                color: AppColors.grey1,
                fontSize: sizer.w(14),
              ),

              SizedBox(height: sizer.h(24)),

              // Content sections
              _buildSection(
                title: '1. Information We Collect',
                content:
                    'We collect information you provide directly to us, such as when you create an account, use our services, or contact us for support. This may include your name, email address, phone number, and location data.',
                sizer: sizer,
              ),

              _buildSection(
                title: '2. How We Use Your Information',
                content:
                    'We use the information we collect to provide, maintain, and improve our services, communicate with you, process transactions, and ensure the safety and security of our platform.',
                sizer: sizer,
              ),

              _buildSection(
                title: '3. Information Sharing',
                content:
                    'We do not sell, trade, or otherwise transfer your personal information to third parties without your consent, except as described in this policy or as required by law.',
                sizer: sizer,
              ),

              _buildSection(
                title: '4. Data Security',
                content:
                    'We implement appropriate security measures to protect your personal information against unauthorized access, alteration, disclosure, or destruction. However, no method of transmission over the internet is 100% secure.',
                sizer: sizer,
              ),

              _buildSection(
                title: '5. Location Data',
                content:
                    'We collect location data to provide route recommendations and safety alerts. You can control location permissions through your device settings.',
                sizer: sizer,
              ),

              _buildSection(
                title: '6. Cookies and Tracking',
                content:
                    'We use cookies and similar tracking technologies to enhance your experience, analyze usage patterns, and improve our services.',
                sizer: sizer,
              ),

              _buildSection(
                title: '7. Your Rights',
                content:
                    'You have the right to access, update, or delete your personal information. You can also opt out of certain communications and data collection practices.',
                sizer: sizer,
              ),

              _buildSection(
                title: '8. Children\'s Privacy',
                content:
                    'Our services are not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13.',
                sizer: sizer,
              ),

              _buildSection(
                title: '9. Changes to This Policy',
                content:
                    'We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Last updated" date.',
                sizer: sizer,
              ),

              _buildSection(
                title: '10. Contact Us',
                content:
                    'If you have any questions about this Privacy Policy or our privacy practices, please contact us at support@sovangel.com.',
                sizer: sizer,
              ),

              SizedBox(height: sizer.h(30)),

              // Data Control Section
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
                      text: 'Your Data Control',
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                      fontSize: sizer.w(16),
                    ),
                    SizedBox(height: sizer.h(8)),
                    AppText(
                      text:
                          'You have control over your personal data. You can:',
                      fontWeight: FontWeight.w400,
                      color: AppColors.grey1,
                      fontSize: sizer.w(14),
                    ),
                    SizedBox(height: sizer.h(8)),
                    _buildBulletPoint('Access and download your data', sizer),
                    _buildBulletPoint(
                      'Update your personal information',
                      sizer,
                    ),
                    _buildBulletPoint('Delete your account and data', sizer),
                    _buildBulletPoint(
                      'Opt out of marketing communications',
                      sizer,
                    ),
                    _buildBulletPoint('Control location data sharing', sizer),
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

  Widget _buildBulletPoint(String text, AppSizer sizer) {
    return Padding(
      padding: EdgeInsets.only(left: sizer.w(8), bottom: sizer.h(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: sizer.h(6), right: sizer.w(8)),
            height: sizer.h(4),
            width: sizer.w(4),
            decoration: BoxDecoration(
              color: AppColors.goldenAmber2,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: AppText(
              text: text,
              fontWeight: FontWeight.w400,
              color: AppColors.grey1,
              fontSize: sizer.w(14),
            ),
          ),
        ],
      ),
    );
  }
}
