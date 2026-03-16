import 'package:edu_management/register.dart';

class HomeController extends CoreViewModel {
  final bannerList = [
    AppImage.banner,
    AppImage.banner,
    AppImage.banner,
  ];
  late final bannerController = create(PageController());
  final homeService = HomeService(); 

  List<Class> todaySchedules = []; 

  void onLoad(BuildContext context) async {
    setBusy(true); 
    todaySchedules = await homeService.getClass(dayOfWeek: DateTime.now().weekday, limit: 3);
    setBusy(false); 
  }
}