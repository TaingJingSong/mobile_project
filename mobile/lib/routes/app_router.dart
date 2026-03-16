import 'package:edu_management/register.dart';

class MyNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    Logger.log(
      name: 'Push',
      'Pushed route: ${route.settings.name}, Previous route: ${previousRoute?.settings.name ?? 'none'}',
    );
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    Logger.log(
      name: 'Pop',
      'Popped route: ${route.settings.name}, Previous route: ${previousRoute?.settings.name ?? 'none'}',
    );
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    Logger.log(
      name: 'Replace',
      'Replaced route: ${newRoute?.settings.name}, Old route: ${oldRoute?.settings.name ?? 'none'}',
    );
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    Logger.log(
      name: 'Remove',
      'Removed route: ${route.settings.name}, Previous route: ${previousRoute?.settings.name ?? 'none'}',
    );
  }
}

final GoRouter router = GoRouter(
  navigatorKey: GlobalKeySingleton.instance.rootNavigatorKey,
  initialLocation: Routes.splashView,
  refreshListenable: LangSingleton.instance,
  observers: [MyNavigatorObserver()], // Add the observer here
  routes: <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return RootNavbar(
          state: state,
          navigationShell: navigationShell, 
        );
      },
      branches: [
        StatefulShellBranch(
          preload: true, 
          navigatorKey: GlobalKeySingleton.instance.homeNavigatorKey,
          routes: [
            GoRoute(
              path: Routes.homeView,
              pageBuilder: (_, __) =>
                  const NoTransitionPage(child: HomeScreen()),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: GlobalKeySingleton.instance.classNavigatorKey,
          routes: [
            GoRoute(
              path: Routes.classView,
              pageBuilder: (_, __) =>
                  const NoTransitionPage(child: ClassScreen()),
            ),
          ],
        ),
        // StatefulShellBranch(
        //   navigatorKey: GlobalKeySingleton.instance.assigmentnNavigatorKey,
        //   routes: [
        //     GoRoute(
        //       path: Routes.assignmentView,
        //       pageBuilder: (_, __) =>
        //           const NoTransitionPage(child: AssignmentScreen()),
        //     ),
        //   ],
        // ),
        StatefulShellBranch(
          navigatorKey: GlobalKeySingleton.instance.profileNavigatorKey,
          routes: [
            GoRoute(
              path: Routes.profileView,
              pageBuilder: (_, __) =>
                  const NoTransitionPage(child: ProfileScreen()),
            ),
          ],
        ),
      ],
    ),
    GoRoute(path: Routes.boardingView, builder: (_, __) => const BoardingScreen()),
    GoRoute(path: Routes.loginView, builder: (_, __) => const LoginScreen()),
    GoRoute(path: Routes.splashView, builder: (_, __) => const SplashScreen()),
    GoRoute(path: Routes.classDetailView, builder: (_, __) => const ClassDetailScreen()),
    GoRoute(path: Routes.createClassView, builder: (_, __) => const CreateClassScreen()),
    GoRoute(path: Routes.createAssignView, builder: (_, __) => const CreateAssignmentScreen()),
    GoRoute(path: Routes.assignmentDetailView, builder: (_, __) => const AssignmentDetailScreen()),
    GoRoute(path: Routes.profileInformationView, builder: (_, __) => const ProfileInformationScreen()),
    GoRoute(path: Routes.editProfileInformationView, builder: (_, __) => const EditProfileInformationScreen()),
    GoRoute(path: Routes.changePasswordView, builder: (_, __) => const ChangePasswordScreen()),
    GoRoute(path: Routes.checkAttendanceView, builder: (_, __) => const CheckAttendanceScreen()),
    GoRoute(path: Routes.addMemberView, builder: (_, __) => const AddMemberScreen()),
  ],
);