import 'package:edu_management/register.dart';

class BoardingController extends CoreViewModel {
  List<BoardingModel> boardingList = [
    BoardingModel(
      title: 'Welcome to EduManager',
      description: 'Manage your school life easily — track classes, attendance, and grades in one place.',
      image: 'assets/images/boarding1.png',
    ),
    BoardingModel(
      title: 'For Teacher',
      description: 'Create assignments, mark attendance, and check student progress anytime.',
      image: 'assets/images/boarding2.png',
    ),
    BoardingModel(
      title: 'For Student',
      description: 'View your grades, assignments, and class schedule — all in one app.',
      image: 'assets/images/boarding3.png',
    ),
  ];

  late final pageController = create(PageController());
  int? index;

  void onLoad(BuildContext context) {}
  void onPageChange(int? index) {
    index = index;
    notifyListeners();
  }
}