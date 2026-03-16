abstract class AppEndpoint {
  static const me = 'users/me';
  static const login = 'users/login';
  static const logout = 'users/logout';
  static const updateUser = 'users';

  static const listClass = 'm/list-classes';
  static const getClassDetail = 'm/class';
  static const createClass = 'm/class';
  static const updateClass = 'class';
  static const deleteClass = 'class';
  static const joinClass = 'm/class/join-class';

  static const createAssignment = 'assignment/';
  static const getMyAssignments = 'm/my-assignments-by-class';

  static const uploadFile = 'file/upload';
  static const removeMember = 'members';
  static const changeMemberRole = 'member';

  static const submitAttendance = 'attendance/bulk';
  static const getAttendanceSummary = 'm/attendance/summary';
}