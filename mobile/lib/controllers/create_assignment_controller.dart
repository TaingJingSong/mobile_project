import 'package:edu_management/register.dart';

class CreateAssignmentController extends CoreViewModel {
  final classService = getIt<ClassService>(); 
  late String classId;
  List<File> files = [];

  late final titleController        = create(TextEditingController());
  late final deadlineController     = create(TextEditingController());
  late final descriptionController  = create(TextEditingController());

  void onLoad(BuildContext context) {
    classId = GoRouter.of(context).state.extra as String;
  }

  void onCreateAssignment(BuildContext context) async {
    final data = {
      'class_id'    : classId, 
      'title'       : titleController.text,
      'description' : descriptionController.text,
      'due_date'    : deadlineController.text,
      'file_url'    : '',
    };

    final success = await classService.createAssignment(data);

    if (files.isNotEmpty) {
      final fileSuccess = await classService.uploadFile(files.first, {'folder': 'assignments', 'class_id': classId});
      if (fileSuccess) {
        showSnackBar(message: 'Upload File Successfully');
      }
    }

    if (success && context.mounted) {
      showSnackBar(message: 'Create Assignment Successfully');
      context.pop(); 
    }
  }

  void addFile() async {
    final file = await FilePickerService.pickFile(); 

    if (file != null) {
      files.clear(); 
      files.add(file); 
      notifyListeners();
    }
  }

  void deleteFile() {
    files.clear(); 
    notifyListeners();
  }
}