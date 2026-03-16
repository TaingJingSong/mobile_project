import 'package:edu_management/register.dart';

class Footer extends StatefulWidget {
  const Footer({super.key});

  @override
  State<Footer> createState() => _FooterState();
}

class _FooterState extends State<Footer> {
  String version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final ver = await AppInfo.appVersion;
    if (mounted) {
      setState(() {
        version = ver;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false, 
      minimum: EdgeInsets.only(bottom: Platform.isIOS ? 10 : 20),
      child: Column(
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          CustomText(text: 'Version $version'),
        ],
      ),
    );
  }
}