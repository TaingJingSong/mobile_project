import 'package:edu_management/register.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

final GetIt getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton<LoginService>(() => LoginService());
  getIt.registerLazySingleton<HomeService>(() => HomeService());
  getIt.registerLazySingleton<ClassService>(() => ClassService());
  getIt.registerLazySingleton<AuthService>(() => AuthService());
  getIt.registerLazySingleton<AssignmentService>(() => AssignmentService());
  getIt.registerLazySingleton<UserService>(() => UserService());
  getIt.registerLazySingleton<AttendanceService>(() => AttendanceService());
}

List<SingleChildWidget> providers = [
  ChangeNotifierProvider(create: (_) => ThemeViewModel()),
  ChangeNotifierProvider.value(value: LangSingleton.instance),
  ChangeNotifierProvider.value(value: SplashController()),
  ChangeNotifierProvider.value(value: LoginController()),
  ChangeNotifierProvider.value(value: HomeController()),
  ChangeNotifierProvider.value(value: ClassController()),
  ChangeNotifierProvider.value(value: ProfileController()),
  ChangeNotifierProvider.value(value: ClassDetailController()),
  ChangeNotifierProvider(create: (_) => CustomTimeLineViewModel()),
  ChangeNotifierProvider(create: (_) => CreateClassController()),
  ChangeNotifierProvider(create: (_) => AssignmentController()),
  ChangeNotifierProvider(create: (_) => AuthNotifier()),
  ChangeNotifierProvider(create: (_) => CreateAssignmentController()),
  ChangeNotifierProvider(create: (_) => AssignmentDetailController()),
  ChangeNotifierProvider(create: (_) => ProfileInformationController()),
  ChangeNotifierProvider(create: (_) => EditProfileInformationController()),
  ChangeNotifierProvider(create: (_) => ChangePasswordController()),
  ChangeNotifierProvider(create: (_) => CheckAttendanceController()),
  ChangeNotifierProvider(create: (_) => GlobalUserSingleton.instance),
];
