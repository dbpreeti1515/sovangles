import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/core/constants/app_colors.dart';
import 'package:sovangels/modules/tab_bar_controller/sos/controllers/sos_controller.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the GetX controller
    final SosController controller = Get.put(SosController());

    return Scaffold(
      backgroundColor: AppColors.white1,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'SOS',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(
        () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: controller.isSosActive ? Colors.orange : Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color:
                          (controller.isSosActive ? Colors.orange : Colors.red)
                              .withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  controller.isSosActive ? Icons.check : Icons.warning,
                  size: 60,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                controller.isSosActive ? 'SOS SENT!' : 'Emergency SOS',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: controller.isSosActive ? Colors.orange : Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                controller.isSosActive
                    ? 'Emergency alert has been sent!'
                    : 'Press the button below to send emergency alert',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: AppColors.grey1),
              ),
              const SizedBox(height: 16),
              Text(
                controller.emergencyStatus,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: controller.isSosActive
                    ? null
                    : () => controller.sendSosAlert(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: controller.isSosActive
                      ? Colors.grey
                      : Colors.red,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  controller.isSosActive ? 'SOS SENT' : 'SEND SOS',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (controller.emergencyCount > 0) ...[
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => controller.resetEmergencyCount(),
                  child: const Text(
                    'Reset Count',
                    style: TextStyle(color: AppColors.grey1),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
