import 'package:edu_management/register.dart';

class ClassDetailController extends CoreViewModel {
  Class?                    classData;
  final                     classService = getIt<ClassService>(); 
  final                     attendanceService = getIt<AttendanceService>();
  late final TabController  tabController;

  final taps = [
    ClassDetailTap(label: 'Overview'), 
    ClassDetailTap(label: 'Members'), 
    ClassDetailTap(label: 'Attendances'), 
    ClassDetailTap(label: 'Assignment'), 
  ];

  final settingMenus = [
    BottomSheetItem(label: 'Copy Class Code', icon: AppImage.copy), 
    BottomSheetItem(label: 'Edit', icon: AppImage.edit), 
    BottomSheetItem(label: 'Delete', color: AppColor.dayColor, icon: AppImage.delete), 
  ];

  final memberMenus = [
    BottomSheetItem(label: 'Remove', color: AppColor.dayColor, icon: AppImage.delete), 
    BottomSheetItem(label: 'Promote to Admin', icon: AppImage.edit), 
    BottomSheetItem(label: 'Demote to Member', icon: AppImage.edit), 
  ];

  final attendanceMenus = [
    BottomSheetItem(label: 'Present', icon: AppImage.edit), 
    BottomSheetItem(label: 'Absent', icon: AppImage.edit), 
    BottomSheetItem(label: 'Late', icon: AppImage.edit), 
    BottomSheetItem(label: 'Leave', icon: AppImage.edit), 
  ];

  int get tabIndex => tabController.index;
  
  bool get admin => classData?.members?.any((member) => member.memberUser?.id == GlobalUserSingleton.instance.user?.id && member.role == 'ADMIN') ?? false;
  bool get owner => classData?.members?.any((member) => member.memberUser?.id == GlobalUserSingleton.instance.user?.id && member.role == 'OWNER') ?? false;

  late String classId;
  int present = 0, absent = 0, late = 0, permission = 0;

  void onLoad(BuildContext context, TickerProvider vsync) async {
    tabController = create(TabController(length: taps.length, vsync: vsync)); 
    tabController.addListener(listener);
    setBusy(true, useOverlayLoader: true); 
    classId = GoRouter.of(context).state.extra as String;
    classData = await classService.getClassDetail(classId);
    final summary = await attendanceService.getAttendanceSummary(classId);
    present = summary['present'] ?? 0;
    absent = summary['absent'] ?? 0;
    late = summary['late'] ?? 0;
    permission = summary['permission'] ?? 0;
    setBusy(false, useOverlayLoader: true); 
  }

  void listener() {
    notifyListeners();
  }

  Future<void> load() async {
    setBusy(true, useOverlayLoader: true); 
    classData = await classService.getClassDetail(classId);
    setBusy(false, useOverlayLoader: true); 
  }

  Future<void> onDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return CustomDialog(
          title: 'Delete Class',
          message: 'Are you sure you want to delete this class?',
          leftButton: CustomDialogButton(
            label: 'Cancel',
            onPressed: () => context.pop(false),
          ),
          rightButton: CustomDialogButton(
            label: 'Delete',
            onPressed: () => context.pop(true),
          ),
        );
      },
    );
    if (confirm == null || !confirm || !context.mounted) return;
    setBusy(true, useOverlayLoader: true); 
    final id = GoRouter.of(context).state.extra as String;
    final result = await classService.deleteClass(id);
    if (result && context.mounted) {
      showSnackBar(message: 'Class deleted successfully');
      context.pop();
    }
    setBusy(false, useOverlayLoader: true); 
  }

  Future<void> onRefresh(BuildContext context) async {
    final id = GoRouter.of(context).state.extra as String;
    classData = await classService.getClassDetail(id);
    notifyListeners();
  }

  Future<void> onRemoveMember(String memberId) async {
    setBusy(true, useOverlayLoader: true); 
    final result = await classService.removeMember(classId, memberId);
    if (result) {
      showSnackBar(message: 'Member removed successfully');
      load();
    }
    setBusy(false, useOverlayLoader: true); 
  }

  Future<void> onPromoteMember(String memberId, String role) async {
    setBusy(true, useOverlayLoader: true); 
    final result = await classService.promoteMember(classId, memberId, role);
    if (result) {
      showSnackBar(message: 'Changed member role successfully');
      load();
    }
    setBusy(false, useOverlayLoader: true); 
  }
}

class ClassDetailTap {
  String label; 
  String? icon;

  ClassDetailTap({required this.label, icon}); 
}