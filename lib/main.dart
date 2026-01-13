import 'package:flutter/material.dart';
import 'birthday_database.dart';
import 'coverpage.dart'; // ✅ Keep your cover page import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BirthdayDatabase.instance.database;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Yearly Calendar with Birthdays',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.purpleAccent,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
      ),
      home: const CoverPage(),
    );
  }
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  int selectedYear = DateTime.now().year;
  Map<DateTime, String> birthdayDates = {};

  @override
  void initState() {
    super.initState();
    loadBirthdays();
  }

  void handleLongPress(DateTime date) async {
    final matchingEntries = birthdayDates.entries.where(
      (entry) =>
          entry.key.day == date.day &&
          entry.key.month == date.month &&
          entry.key.year == date.year,
    );

    if (matchingEntries.isEmpty) return;

    final name = matchingEntries.first.value;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Birthday'),
        content: Text(
          'Delete birthday for $name on ${date.day}/${date.month}/${date.year}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await BirthdayDatabase.instance.deleteBirthday(date);
      loadBirthdays();
    }
  }

  Future<void> loadBirthdays() async {
    final data = await BirthdayDatabase.instance.getBirthdays();
    final newMap = <DateTime, String>{};
    for (var entry in data) {
      entry.forEach((date, name) {
        newMap[date] = name;
      });
    }
    setState(() {
      birthdayDates = newMap;
    });
  }

  Future<void> addBirthday(DateTime date, String name) async {
    await BirthdayDatabase.instance.insertBirthday(name, date);
    loadBirthdays();
  }

  void showBirthdayDialog(DateTime date) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Birthday for ${date.day}/${date.month}/${date.year}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Enter name',
            prefixIcon: Icon(Icons.person),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                addBirthday(date, name);
              }
              Navigator.of(context).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Widget buildCalendarForMonth(int month) {
    final firstDay = DateTime(selectedYear, month, 1);
    final lastDay = DateTime(selectedYear, month + 1, 0);
    final days = List<DateTime>.generate(
      lastDay.day,
      (i) => DateTime(selectedYear, month, i + 1),
    );

    return Card(
      elevation: 4,
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              "${getMonthName(month)} $selectedYear",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: days.map((date) {
                final birthdayEntry = birthdayDates.entries.firstWhere(
                  (entry) =>
                      entry.key.month == date.month &&
                      entry.key.day == date.day &&
                      entry.key.year <= selectedYear,
                  orElse: () => MapEntry(DateTime(2000), ''),
                );
                final isBirthday = birthdayEntry.value.isNotEmpty;
                final name = birthdayEntry.value;
                return GestureDetector(
                  onTap: () => showBirthdayDialog(date),
                  onLongPress: () => handleLongPress(date),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      gradient: isBirthday
                          ? const LinearGradient(
                              colors: [Colors.pinkAccent, Colors.orangeAccent],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : const LinearGradient(
                              colors: [Colors.white, Color(0xFFEDE7F6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 3,
                          offset: const Offset(1, 1),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${date.day}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isBirthday
                                  ? Colors.white
                                  : Colors.deepPurpleAccent,
                            ),
                          ),
                          if (isBirthday)
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF3E5F5), Color(0xFFE1BEE7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('🎂 Yearly Calendar'),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const CoverPage()),
              );
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: loadBirthdays,
            ),
          ],
        ),

        body: Column(
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Select Year: ', style: TextStyle(fontSize: 16)),
                DropdownButton<int>(
                  value: selectedYear,
                  dropdownColor: Colors.white,
                  items: List.generate(DateTime.now().year - 1900 + 1, (i) {
                    int year = 1900 + i;
                    return DropdownMenuItem(value: year, child: Text('$year'));
                  }),
                  onChanged: (value) {
                    setState(() {
                      selectedYear = value!;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: List.generate(12, (i) {
                      return buildCalendarForMonth(i + 1);
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String getMonthName(int month) {
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return monthNames[month - 1];
  }
}
