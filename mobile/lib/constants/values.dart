const List<Map<String, int>> dayOfWeek = [
  {'Monday':  1},
  {'Tuesday': 2},
  {'Wednesday': 3},
  {'Thursday': 4},
  {'Friday': 5},
  {'Saturday': 6},
  {'Sunday': 7},
];

String? validate(String? value, String? label) {
  if (value == null || value.isEmpty) {
    return '$label is required';
  }
  return null;
}

const List<String> gender = ['Male', 'Female'];