import 'package:edu_management/register.dart';
import 'package:provider/provider.dart';

extension StringTranslate on String {
  String tr(
    BuildContext? context, {
    Map<String, String>? params,
    String? fallback,
    String prefix = '(', 
    String suffix = ')',
    bool enabledWrapPrefixSuffix = false,
  }) {
    final lang = context?.read<LangSingleton>();
    String value =
        lang?.language.data?[this] ??
      lang?.fallbackLanguage.data?[this] ??
        fallback ??
        this;

    if (params != null) {
      params.forEach((key, val) {
        if (!enabledWrapPrefixSuffix) {
          value = value.replaceAll('{$key}', val);
        } else {
          value = value.replaceAll('{$key}', '$prefix$val$suffix');
        }
      });
    }

    return value;
  }

  static const _khmerDigits = ['០', '១', '២', '៣', '៤', '៥', '៦', '៧', '៨', '៩'];

  String get khmerNumber => replaceAllMapped(RegExp(r'\d'), (m) => _khmerDigits[int.parse(m[0]!)]);
}