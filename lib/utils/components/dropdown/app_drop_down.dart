import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';

class CustomExpandedDropdown extends StatefulWidget {
  final DropdownController controller;
  final String hintText;
  final String? title;
  final double? buttonWidth;
  final double? buttonHeight;
  final List<String> listOfItems;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged; // <-- add this

  const CustomExpandedDropdown({
    super.key,
    required this.controller,
    this.buttonWidth,
    this.buttonHeight,
    this.hintText = "Select an option",
    required this.listOfItems,
    this.title,
    this.validator,
    this.onChanged,
  });

  @override
  State<CustomExpandedDropdown> createState() => _CustomExpandedDropdownState();
}

class _CustomExpandedDropdownState extends State<CustomExpandedDropdown> {
  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return FormField<String>(
      initialValue: widget.controller.valueSelected.value.isEmpty
          ? null
          : widget.controller.valueSelected.value,
      validator: widget.validator,
      builder: (FormFieldState<String> field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.title != null && widget.title!.isNotEmpty)
              AppText(
                text: widget.title!,
                fontSize: sizer.w(13),
                fontWeight: FontWeight.w600,
                color: AppColors.shelterBlack,
                maxLines: 1,
                textAlign: TextAlign.start,
              ),
            SizedBox(height: sizer.h(5)),
            Obx(
              () => InkWell(
                onTap: () {
                  widget.controller.toggleDropdown();
                  FocusScope.of(context).unfocus();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(sizer.w(10)),
                    border: Border.all(color: AppColors.greyBorder),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: widget.buttonWidth ?? sizer.w(362),
                        height: widget.buttonHeight ?? sizer.h(52),
                        padding: EdgeInsets.symmetric(
                          vertical: sizer.h(12),
                          horizontal: sizer.w(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppText(
                              text:
                                  widget.controller.valueSelected.value.isEmpty
                                  ? widget.hintText
                                  : widget.controller.valueSelected.value,
                              fontWeight: FontWeight.w500,
                              fontSize: sizer.w(14),
                              color: AppColors.shelterBlack,
                            ),

                            Icon(
                              widget.controller.isOpen.value
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: AppColors.shelterBlack,
                              size: sizer.w(30),
                            ),
                          ],
                        ),
                      ),
                      if (widget.controller.isOpen.value)
                        Divider(height: 1, color: AppColors.greyBorder),
                      if (widget.controller.isOpen.value)
                        SizedBox(
                          height: sizer.h(210),
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: widget.listOfItems.length,
                            separatorBuilder: (_, __) =>
                                Divider(height: 1, color: AppColors.greyBorder),
                            itemBuilder: (context, index) {
                              final option = widget.listOfItems[index];
                              return InkWell(
                                onTap: () {
                                  field.didChange(
                                    option,
                                  ); // ✅ update FormField state
                                  widget.controller.selectOption(option);
                                  widget.controller.toggleDropdown();
                                  widget.onChanged?.call(option);
                                },
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  padding: EdgeInsets.symmetric(
                                    vertical: sizer.h(10),
                                    horizontal: sizer.w(5),
                                  ),
                                  child: AppText(
                                    text: option,
                                    color: AppColors.shelterBlack,
                                    fontSize: sizer.w(14),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (field.hasError) // ✅ show error message
              Padding(
                padding: EdgeInsets.only(top: sizer.h(2), left: sizer.w(20)),
                child: Text(
                  field.errorText ?? '',
                  style: TextStyle(
                    color: AppColors.redAlert,
                    fontSize: sizer.w(12),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class DropdownController extends GetxController {
  var isOpen = false.obs;
  var valueSelected = "".obs;
  var buttonStates = <String, bool>{}.obs;

  void toggleDropdown() {
    isOpen.value = !isOpen.value;
  }

  void closeDropdown() {
    isOpen.value = false;
  }

  void selectOption(String option) {
    buttonStates.updateAll((key, value) => false);
    buttonStates[option] = true;
    valueSelected.value = option;
  }

  void initializeButtonStates(List<String> items) {
    buttonStates.clear();
    for (var item in items) {
      buttonStates[item] = false;
    }
  }

  bool isSelected(String option) {
    return buttonStates[option] ?? false;
  }
}
