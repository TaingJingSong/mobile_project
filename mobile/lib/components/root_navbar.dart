import 'dart:developer';

import 'package:edu_management/register.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';

class RootNavbar extends StatelessWidget {
  RootNavbar({super.key, required this.navigationShell, required this.state});
  final StatefulNavigationShell navigationShell;
  final GoRouterState state;

  final _menus = [
  _MenuItem('Home', AppImage.homeTab, AppImage.homeTabActive),
  _MenuItem('Class', AppImage.classTab, AppImage.classTabActive), 
  // _MenuItem('Assignment', AppImage.assignment, AppImage.assignmentActive),
  _MenuItem('Profile', AppImage.profileTab, AppImage.profileTabActive),
];

  @override
  Widget build(BuildContext context) {
    int currentIndex = navigationShell.currentIndex;
    final theme = Theme.of(context);
    context.watch<LangSingleton>(); 

    return ShowCaseWidget(
      builder: (context) => Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: navigationShell,
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: context.isDarkMode ? AppColor.blackColor : context.secondaryContainer,
                boxShadow: [
                  BoxShadow(
                    color: context.isDarkMode ? const Color(0xff4c4b4b).withValues(alpha: 0.5) : theme.colorScheme.secondaryContainer.withAlpha(50),
                    offset: Offset(0, context.isDarkMode ? -4 : -1),
                    blurRadius: context.isDarkMode ? 26.7 : 10,
                  ),
                ],
              ),
              child: DefaultTabController(
                length: _menus.length,
                initialIndex: currentIndex,
                child: TabBar(
                  splashFactory: NoSplash.splashFactory,
                  indicatorColor: AppColor.primaryColor,
                  indicator: BoxDecoration(
                    border: const Border(top: BorderSide(color: AppColor.primaryColor, width: 2)),
                    borderRadius: BorderRadius.circular(1),
                  ),
                  dividerHeight: 0,
                  unselectedLabelColor: theme.bottomAppBarTheme.color,
                  labelColor: AppColor.primaryColor,
                  labelStyle: const TextStyle(fontSize: 10),
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicatorPadding: const EdgeInsets.symmetric(horizontal: 10),
                  onTap: (index) {
                    navigationShell.goBranch(index, initialLocation: index == currentIndex ? false : true,);
                  },
                  tabs: List.generate(_menus.length, (index) => _BuildBottonNavigationItem(index: index, selectedIndex: navigationShell.currentIndex, menu: _menus[index])),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BuildBottonNavigationItem extends StatelessWidget {
  const _BuildBottonNavigationItem({required this.index, required this.selectedIndex, required this.menu});
  final int index; 
  final int selectedIndex;
  final _MenuItem menu; 

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: Platform.isIOS ? false : true, 
      minimum: EdgeInsets.only(bottom: Platform.isIOS ? 10 : 0),
      child: Tooltip(
        message: menu.name,
        preferBelow: false,
        child: Tab(
          icon: SvgPicture.asset(
            selectedIndex == index ? menu.activeIcon : menu.icon,
            colorFilter: ColorFilter.mode(index == selectedIndex ? AppColor.primaryColor : Theme.of(context).bottomAppBarTheme.color ?? AppColor.disableColor, BlendMode.srcIn),
            width: 22,
            height: 22,
          ),
          child: CustomText(text: menu.name, setColor: false, fontSize: 12),
        ),
      ),
    );
  }
}

class _MenuItem {
  String name; 
  String icon;
  String activeIcon; 

  _MenuItem(this.name, this.icon, this.activeIcon); 
}

bool _routeCheck(List<RouteBase> routes, String path) {
  final isExisted = routes.any((route) {
    if (route is GoRoute) {
      return route.path == path;
    }
    else if (route is ShellRoute) {
      return _routeCheck(route.routes, path);
    }
    return false;
  });

  return isExisted;
}

bool  isPathExisted(BuildContext context, String path) {
  try {
    final isExisted = _routeCheck(GoRouter.of(context).configuration.routes, path);

    return isExisted;
  }
  catch (e) {
    log('Check Exist Path Error: ${e.toString()}');
    return false;
  }
}
