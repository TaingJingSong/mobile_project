import 'package:edu_management/register.dart';

class EmptyWidget extends StatelessWidget {
  const EmptyWidget({super.key, this.text = 'No data found', this.size = 60, this.fontSize = 20});
  final String text;
  final double size; 
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // SvgPicture.asset(AppImage.empty, width: size, height: size),
        const SizedBox(height: 32.0),
        CustomText(
          text: text,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          color: context.tertiaryContainer,
        ),
        const SizedBox(height: 32.0),
      ],
    );
  }
}
