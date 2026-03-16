
import 'package:edu_management/register.dart';

class CheckAttendanceController extends CoreViewModel {
  final classService     = getIt<ClassService>();
  final attendanceService = getIt<AttendanceService>();

  Class?    classData;
  Schedules? schedule;
  DateTime? attendanceDate;
  List<Members> members = [];
  Map<String, AttendanceStatus> records = {};

  List<Members> get selectedMembers =>
      members.where((m) => m.role == 'MEMBER' && records.containsKey(m.id)).toList();

  String get availableDays {
    final days = classData?.schedules?.map((s) {
      const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final idx = (s.dayOfWeek ?? 1) - 1;
      return idx >= 0 && idx < names.length ? names[idx] : '';
    }).where((d) => d.isNotEmpty).toList() ?? [];
    return days.join(', ');
  }

  Future<void> onLoad(BuildContext context) async {
    showLoader();
    classData = GoRouter.of(context).state.extra as Class;
    attendanceDate = DateTime.now();
    _matchSchedule();
    members = await classService.getMembers(classData?.id ?? '');
    hideLoader();
    notifyListeners();
  }

  void _matchSchedule() {
    final date = attendanceDate ?? DateTime.now();
    final isToday = DateUtil.isSameDay(date, DateTime.now());

    schedule = classData?.schedules?.firstWhereOrNull((s) {
      if (s.dayOfWeek != date.weekday) return false;

      if (isToday) {
        return DateUtil.isWithinTime(s.startTime ?? '', s.endTime ?? '');
      }

      return true;
    });
  }

  Future<void> onPickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: attendanceDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    attendanceDate = picked;
    _matchSchedule();
    notifyListeners();
  }

  void setStatus(String memberId, AttendanceStatus status) {
    records[memberId] = status;
    notifyListeners();
  }

  void markAll(AttendanceStatus status) {
    for (final m in members.where((m) => m.role == 'MEMBER')) {
      if (m.id != null) records[m.id!] = status;
    }
    notifyListeners();
  }

  Future<void> onSubmit(BuildContext context) async {
    if (schedule == null) {
      showSnackBar(
        message: 'No schedule found for ${DateFormat('dd MMM yyyy').format(attendanceDate ?? DateTime.now())}',
        type: SnackBarType.error,
      );
      return;
    }

    final ms = members.where((e) => e.role == 'MEMBER').toList();
    final unmarked = ms.where((m) => !records.containsKey(m.id)).toList();

    if (unmarked.isNotEmpty) {
      await showDialog(
        context: context,
        builder: (_) => CustomDialog(
          type: DialogType.warning,
          title: 'Unmarked Students',
          message: '${unmarked.length} student(s) have not been marked. Submit anyway?',
          leftButton: const CustomDialogButton(label: 'Cancel'),
          rightButton: CustomDialogButton(
            label: 'Submit Anyway',
            onPressed: () {
              context.pop();
              _submitAttendance(context);
            },
          ),
        ),
      );
      return;
    }

    await _submitAttendance(context);
  }

  Future<void> _submitAttendance(BuildContext context) async {
    try {
      final attendances = records.entries.map((entry) {
        final member = members.firstWhere((m) => m.id == entry.key);
        return AttendanceModel(
          classId:    classData?.id?.toString() ?? '',
          userId:     member.memberUser?.id?.toString() ?? '',
          scheduleId: schedule?.id?.toString() ?? '',
          date:       attendanceDate ?? DateTime.now(),
          status:     entry.value.apiValue,
          remark:     '',
        );
      }).toList();

      await attendanceService.submitAttendance(attendances, DateFormat('yyyy-MM-dd').format(attendanceDate ?? DateTime.now()));
      showSnackBar(message: 'Attendance submitted successfully', type: SnackBarType.success);
      if (context.mounted) context.pop();
    } catch (e) {
      // showSnackBar(message: e.toString(), type: SnackBarType.error);
    }
  }
}