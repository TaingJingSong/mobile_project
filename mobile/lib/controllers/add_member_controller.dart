
import 'package:edu_management/register.dart';

class AddMemberController extends CoreViewModel {
  final _networkApi = NetworkApi(); 
  final searchController = TextEditingController();

  List<UserModel> searchResults = [];
  List<UserModel> selectedUsers = [];
  Set<String> existingMemberIds = {};
  bool isLoading = false;

  String? classId;

  Future<void> onLoad(BuildContext context) async {
    final extra = GoRouterState.of(context).extra as Class;
    classId = extra.id;
    existingMemberIds = extra.members
        ?.map((m) => m.memberUser?.id ?? '')
        .toSet() ?? {};
  }

  Future<void> onSearch(String query) async {
    if (query.trim().isEmpty) {
      searchResults = [];
      notifyListeners();
      return;
    }
    isLoading = true;
    notifyListeners();

    final res = await _networkApi.get('/users', query: {'search': query.trim()});
    final list = (res.data['data'] as List).map((e) => UserModel.fromJson(e)).toList();

    // Filter out already-existing members
    searchResults = list.where((u) =>
      !selectedUsers.any((s) => s.id == u.id) &&
      !existingMemberIds.contains(u.id)        // ← already in class
    ).toList();
    isLoading = false;
    notifyListeners();
  }

  void selectUser(UserModel user) {
    selectedUsers.add(user);
    searchResults.removeWhere((u) => u.id == user.id);
    notifyListeners();
  }

  void removeUser(UserModel user) {
    selectedUsers.removeWhere((u) => u.id == user.id);
    // Re-add to results if search is active
    if (searchController.text.isNotEmpty) {
      searchResults.insert(0, user);
    }
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
    searchResults = [];
    notifyListeners();
  }

  Future<void> onAdd(BuildContext context) async {
    if (selectedUsers.isEmpty || classId == null) return;
    int successCount = 0;
    List<String> failedUsers = [];

    for (final user in selectedUsers) {
      try {
        await _networkApi.post(
          '/class/$classId/members',
          data: {'user_id': user.id},
        );
        successCount++;
      } catch (_) {
        failedUsers.add(user.fullName);
      }
    }

    if (failedUsers.isNotEmpty) {
      showSnackBar(
        message: '$successCount added. Failed: ${failedUsers.join(', ')}',
        type: SnackBarType.warning,
      );
    } else {
      showSnackBar(
        message: '$successCount member(s) added successfully',
        type: SnackBarType.success,
      );
    }

    if (context.mounted) context.pop(true);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}