import 'package:edu_management/register.dart';

class CreateClassController extends CoreViewModel {
  final classService = getIt<ClassService>();

  late final nameController         = create(TextEditingController());
  late final subjectNameController  = create(TextEditingController());
  late final descriptionController  = create(TextEditingController());
  late final dayOfWeekController    = create(TextEditingController());
  late final startTimeController    = create(TextEditingController());
  late final endTimeController      = create(TextEditingController());
  late final roomController         = create(TextEditingController());
  final globalKey                   = GlobalKey<FormState>();
  final scheduleKey                 = GlobalKey<FormState>();

  List<Schedules> schedules   = []; 
  String title = '';
  bool isEdited = false;
  Class? data;
  String? selectedDay;
  
  void onLoad(BuildContext context) {
    final extra = GoRouter.of(context).state.extra;
    if (extra is List) {
      isEdited = extra[0] as bool; 
      data = extra[1] as Class;
      title = isEdited ? 'Edit Class' : 'Create Class';

      nameController.text = data?.name ?? ''; 
      subjectNameController.text = data?.subject?.firstOrNull?.name ?? '';
      descriptionController.text = data?.description ?? '';
      schedules = data?.schedules ?? [];
      notifyListeners();
    }
  }

  void addSchedule(Schedules schedule) {
    schedules.add(schedule); 
    dayOfWeekController.text  = '';
    startTimeController.text  = ''; 
    endTimeController.text    = ''; 
    roomController.text       = '';
    notifyListeners();
  }

  void onRemoveSchedule(int index) {
    schedules.removeAt(index); 
    notifyListeners();
  }

  void createClass(BuildContext context) async {
    if (globalKey.currentState!.validate() == false) return; 
    showLoader(); 
    final classData = Class(
      name         : nameController.text, 
      description  : descriptionController.text, 
      subject      : [Subject(name: subjectNameController.text)],
      schedules    : schedules,
    );
    final success = isEdited ? await classService.updateClass(data?.id ?? '', classData) : await classService.createClass(classData);
    hideLoader(); 
    if (success && context.mounted) {
      await showDialog(context: context, builder: (context) {
        return CustomDialog(
          title   : 'Success', 
          message : 'Class ${isEdited ? 'updated' : 'created'} successfully', 
        );
      });
      if (context.mounted) context.pop(true);
    }
  }

  void onSelectDay(String day) {
    selectedDay = day; 
    notifyListeners();
  }
}