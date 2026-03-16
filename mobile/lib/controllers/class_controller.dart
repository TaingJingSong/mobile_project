import 'package:edu_management/register.dart';

class ClassController extends CoreViewModel {
  final homeService   = getIt<HomeService>();
  final classService  = getIt<ClassService>(); 
  late final TabController classController;
  bool loadClass = false;

  List<Class> classes     = []; 
  List<Class> allClasses  = []; 

  List<String> tabs = [
    'All', 
    'Schedules',
  ];

  void onLoad(BuildContext context, TickerProvider vsync) async {
    classController = create(TabController(length: tabs.length, vsync: vsync));
    setBusy(true); 
    classes = await homeService.getClass(dayOfWeek: DateTime.now().weekday);
    allClasses = await homeService.getClass();
    setBusy(false); 
  }

  Future<void> onRefresh() async {
    classes = await homeService.getClass(dayOfWeek: DateTime.now().weekday); 
    allClasses = await homeService.getClass(); 
    notifyListeners();
  }

  void onDateChanged(DateTime date) async {
    loadClass = true;
    notifyListeners();
    classes = await homeService.getClass(dayOfWeek: date.weekday);
    loadClass = false;
    notifyListeners();
  }

  Future<void> joinClass(BuildContext context, String classCode) async {
    setBusy(true);
    final sucess = await classService.joinClass(classCode);
    setBusy(false);
    if (sucess) {
      if (!context.mounted) return;
      showDialog(
        context: context,
        builder: (context) {
          return const CustomDialog(
            title: 'Success',
            message: 'Join class successfully',
          );
        },
      );
    }
    notifyListeners();
  }
}