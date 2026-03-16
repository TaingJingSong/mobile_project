import 'package:edu_management/register.dart';

enum TextFieldType { input, date, time }

class CustomTextfield extends StatelessWidget {
  final String labelText;
  final bool isValidate;
  final String? initialValue;
  final TextEditingController? controller;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final FocusNode? focusNode;
  final bool isOnlyTextField;
  final TextInputType keyboardType;
  final bool readOnly;
  final bool isRequired;
  final int? maxLines;
  final bool autofocus;
  final double borderRadius;
  final bool isNoBorder;
  final TextAlign textAlign;
  final int? maxLength;
  final GestureTapCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final Color? suffixIconColor;
  final Color? prefixIconColor;
  final bool obscureText;
  final TextFieldType type;

  const CustomTextfield({
    super.key,
    this.autofocus = false,
    this.initialValue,
    this.controller,
    this.onChanged,
    this.onEditingComplete,
    this.focusNode,
    this.labelText = 'Label',
    this.isOnlyTextField = false,
    this.readOnly = false,
    this.isValidate = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.isRequired = true,
    this.maxLines = 1,
    this.suffixIcon,
    this.borderRadius = 8.0,
    this.textAlign = TextAlign.start,
    this.isNoBorder = false,
    this.maxLength,
    this.onTap,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIconColor,
    this.prefixIconColor,
    this.obscureText = false,
    this.type = TextFieldType.input,
  });

  Future<void> _handleTap(BuildContext context) async {
    if (type == TextFieldType.date) {
      final picked = await showDatePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
        initialDate: DateTime.now(),
      );

      if (picked != null && controller != null) {
        controller!.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
        onChanged?.call(controller!.text);
      }
    }

    if (type == TextFieldType.time && context.mounted) {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (picked != null && controller != null && context.mounted) {
        controller!.text = picked.format(context);
        onChanged?.call(controller!.text);
      }
    }

    onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      autofocus: autofocus,
      textInputAction: textInputAction,
      keyboardType: type == TextFieldType.input
          ? keyboardType
          : TextInputType.none,
      onEditingComplete: onEditingComplete,
      onTap: () => _handleTap(context),
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      onChanged: onChanged,
      initialValue: initialValue,
      readOnly: type != TextFieldType.input || readOnly,
      controller: controller,
      focusNode: focusNode,
      maxLength: maxLength,
      obscureText: obscureText,
      scrollPadding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 50,
      ),
      cursorColor: AppColor.primaryColor,
      decoration: InputDecoration(
        counterText: '',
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
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColor.redColor, width: 0.5),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColor.disableColor, width: 0.5),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColor.redColor, width: 0.5),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        errorStyle: const TextStyle(color: AppColor.redColor, fontSize: 12),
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
        labelText: labelText,
        labelStyle: TextStyle(
          color: AppColor.disableColor.withOpacity(0.9),
          fontSize: 14,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(16.0),
          child: prefixIcon,
        ),
        suffixIconColor: suffixIconColor ?? AppColor.greyColor,
        suffixIcon: switch (type) {
          TextFieldType.input => Padding(
            padding: const EdgeInsets.all(16.0),
            child: suffixIcon,
          ), 
          TextFieldType.date => Padding(
            padding: const EdgeInsets.all(16.0),
            child: SvgPicture.asset(AppImage.datePicker),
          ),
          TextFieldType.time => Padding(
            padding: const EdgeInsets.all(16.0),
            child: SvgPicture.asset(AppImage.datePicker),
          ),
        },
        prefixIconColor: prefixIconColor ?? AppColor.greyColor,
      ),
      textAlign: textAlign,
      validator: (value) => validate(value, labelText),
    );
  }
}