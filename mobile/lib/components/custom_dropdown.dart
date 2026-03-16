import 'package:edu_management/register.dart';

class CustomDropdownField extends StatelessWidget {
  final String labelText;
  final bool isValidate;
  final TextEditingController? controller;
  final List<String> items;
  final bool isRequired;
  final bool isNoBorder;
  final double borderRadius;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? prefixIconColor;
  final Color? suffixIconColor;
  final ValueChanged<String?>? onSelected;
  final List<String> disabledItems;

  const CustomDropdownField({
    super.key,
    required this.items,
    this.controller,
    this.labelText = "Label",
    this.isValidate = false,
    this.isRequired = true,
    this.isNoBorder = false,
    this.borderRadius = 8,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixIconColor,
    this.suffixIconColor,
    this.onSelected,
    this.disabledItems = const [],
  });

  @override
  Widget build(BuildContext context) {
    return DropdownMenuFormField<String>(
      width: double.infinity,
      controller: controller,
      onSelected: onSelected,
      dropdownMenuEntries: items.map((e) {
        return DropdownMenuEntry<String>(
          value: e,
          label: e,
          enabled: !disabledItems.contains(e),
        );
      }).toList(),
      inputDecorationTheme: InputDecorationTheme(
        enabledBorder: isNoBorder
            ? InputBorder.none
            : OutlineInputBorder(
                borderSide: BorderSide(
                  color: isValidate
                      ? AppColor.redColor
                      : AppColor.disableColor.withOpacity(0.5),
                  width: 0.5,
                ),
                borderRadius: BorderRadius.circular(borderRadius),
              ),
        focusedBorder: isNoBorder
            ? InputBorder.none
            : OutlineInputBorder(
                borderSide: BorderSide(
                  color: isValidate
                      ? AppColor.redColor
                      : AppColor.disableColor.withOpacity(0.5),
                ),
                borderRadius: BorderRadius.circular(borderRadius),
              ),
        border: OutlineInputBorder(
          borderSide:
              const BorderSide(color: AppColor.disableColor, width: 0.5),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        errorBorder: OutlineInputBorder(
          borderSide:
              const BorderSide(color: AppColor.redColor, width: 0.5),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide:
              const BorderSide(color: AppColor.redColor, width: 0.5),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        filled: true,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        labelStyle: TextStyle(
          color: AppColor.disableColor.withOpacity(0.9),
          fontSize: 14,
        ),
        errorStyle: const TextStyle(
          color: AppColor.redColor,
          fontSize: 12,
        ),
        prefixIconColor: prefixIconColor ?? AppColor.greyColor,
        suffixIconColor: suffixIconColor ?? AppColor.greyColor,
      ),
      validator: (value) => validate(value, labelText),
    );
  }
}