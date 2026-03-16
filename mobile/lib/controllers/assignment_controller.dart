import 'package:edu_management/register.dart';

class AssignmentController extends CoreViewModel {
  final assignmentService = getIt<AssignmentService>(); 
  List<ClassAssignmentGroup> groups = []; 

  void onLoad(BuildContext context) {
    fetchAssignments(context);
  }

  Future<void> fetchAssignments(BuildContext context) async {
    setBusy(true);
    groups = await assignmentService.getAssignments();
    setBusy(false); 
  }
}