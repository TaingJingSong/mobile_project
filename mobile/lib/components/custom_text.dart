import 'package:edu_management/register.dart';
import 'package:provider/provider.dart';

class CustomText extends StatelessWidget {
  final String? text;
  final Color? color;
  final String? fontFamily;
  final FontWeight? fontWeight;
  final double? fontSize;
  final double? marginBottom;
  final double? marginTop;
  final double? marginLeft;
  final double? marginRight;
  final double? letterSpacing;
  final int? maxLine;
  final Widget? inputIcon;
  final TextAlign? textAlign;
  final TextStyle? textStyle;
  final TextDecoration? textDecoration;
  final TextOverflow? overflow;
  final bool isFixed;
  final bool setColor;
  final TextScaler? textScaler;
  final Map<String, String>? params;

  const CustomText({
    super.key,
    this.text,
    this.color,
    this.fontFamily,
    this.fontWeight,
    this.fontSize,
    this.marginLeft = 0.0,
    this.marginTop = 0.0,
    this.marginBottom = 0.0,
    this.marginRight = 0.0,
    this.letterSpacing = 0.0,
    this.maxLine = 2,
    this.inputIcon,
    this.textAlign = TextAlign.start,
    this.textStyle,
    this.textDecoration,
    this.overflow = TextOverflow.ellipsis,
    this.isFixed = false,
    this.setColor = true,
    this.textScaler,
    this.params, 
  });

  @override
  Widget build(BuildContext context) {
    context.watch<LangSingleton>(); 
    
    return Container(
      margin: EdgeInsets.fromLTRB(
        marginLeft!,
        marginTop!,
        marginRight!,
        marginBottom!,
      ),
      child: Text(
        text?.tr(context, params: params) ?? "",
        style:
            textStyle ??
            TextStyle(
              color: setColor ? color ?? context.tertiary : null,
              fontWeight: fontWeight,
              fontSize: fontSize,
              fontFamily: fontFamily ?? fontFamily,
              letterSpacing: letterSpacing,
              decoration: textDecoration,
              overflow: overflow,
            ),
        textAlign: textAlign,
        maxLines: maxLine,
        overflow: overflow,
        textScaler: textScaler ?? (isFixed ? TextScaler.noScaling : null),
      ),
    );
  }
}