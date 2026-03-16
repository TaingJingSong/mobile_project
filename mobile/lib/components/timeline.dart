import 'package:edu_management/register.dart';
import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:provider/provider.dart';

class CustomTimeLine extends StatelessWidget {
  const CustomTimeLine({
    super.key,
    this.onDateChange,
    this.onSwitchMonth, // Added this
  });

  final void Function(DateTime)? onDateChange;
  final void Function(bool, DateTime)? onSwitchMonth; // Added this

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CustomTimeLineViewModel>();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // MonthFilter now receives the logic from the ViewModel
          MonthFilter(
            onSwitchDate: (value, date) {
              vm.onSwitchMonth(value, date);
              onSwitchMonth?.call(value, date); 
            }, 
            timeLineDate: vm.focusedDate,
          ),
          const SizedBox(height: 10),
          EasyDateTimeLinePicker.itemBuilder(
            itemExtent: 68,
            daySeparatorPadding: 15,
            timelineOptions: const TimelineOptions(height: 90),
            itemBuilder: (context, date, isSelected, isDisabled, isToday, onTap) {
              return GestureDetector(
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 64,
                  margin: const EdgeInsets.symmetric(vertical: 9.0),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue : Colors.grey[200], // Replaced AppColor/context for generic example
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        date.day.toString(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                      Text(
                        DateFormat('EEE').format(date),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            controller: vm.controller,
            focusedDate: vm.focusedDate,
            firstDate: vm.firstDate,
            lastDate: vm.lastDate,
            selectionMode: const SelectionMode.autoCenter(),
            onDateChange: (date) {
              vm.onDateChanged(date);
              onDateChange?.call(date);
            },
            headerOptions: const HeaderOptions(headerType: HeaderType.none),
          ),
        ],
      ),
    );
  }
}

class MonthFilter extends StatelessWidget {
  const MonthFilter({super.key, required this.onSwitchDate, required this.timeLineDate});
  final Function(bool, DateTime) onSwitchDate;
  final DateTime timeLineDate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0, top: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => onSwitchDate(false, timeLineDate),
          ),
          Expanded(
            child: CustomText(
              text: DateFormat('MMM, yyyy').format(timeLineDate),
              fontSize: 16,
              fontWeight: FontWeight.w500,
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
            onPressed: () => onSwitchDate(true, timeLineDate),
          ),
        ],
      ),
    );
  }
}

class CustomTimeLineViewModel extends ChangeNotifier {
  DateTime focusedDate = DateTime.now();
  
  late DateTime firstDate;
  late DateTime lastDate;

  final EasyDatePickerController controller = EasyDatePickerController();

  CustomTimeLineViewModel() {
    _updateRange();
  }

  void _updateRange() {
    firstDate = DateTime(focusedDate.year, focusedDate.month, 1);
    lastDate = DateTime(focusedDate.year, focusedDate.month + 1, 0);
    notifyListeners();
  }

  void onDateChanged(DateTime date) {
    focusedDate = date;
    notifyListeners();
  }

  void onSwitchMonth(bool next, DateTime timeLineDate) {
    if (next) {
      focusedDate = DateTime(focusedDate.year, focusedDate.month + 1, 1);
    } else {
      focusedDate = DateTime(focusedDate.year, focusedDate.month - 1, 1);
    }
    _updateRange();
    
    controller.animateToDate(focusedDate);
  }
}