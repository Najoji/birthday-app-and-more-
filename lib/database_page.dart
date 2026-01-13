import 'package:flutter/material.dart';
import 'birthday_database.dart';
import 'coverpage.dart';

class DatabasePage extends StatefulWidget {
  const DatabasePage({super.key});

  @override
  State<DatabasePage> createState() => _DatabasePageState();
}

class _DatabasePageState extends State<DatabasePage> {
  List<Map<String, dynamic>> birthdays = [];

  @override
  void initState() {
    super.initState();
    loadBirthdays();
  }

  Future<void> loadBirthdays() async {
    final db = await BirthdayDatabase.instance.database;
    final result = await db.query('birthdays', orderBy: 'id ASC');
    setState(() {
      birthdays = result;
    });
  }

  Future<void> deleteBirthday(int id) async {
    final db = await BirthdayDatabase.instance.database;
    await db.delete('birthdays', where: 'id = ?', whereArgs: [id]);
    loadBirthdays();
  }

  void confirmDelete(int id, String name) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Entry"),
        content: Text("Are you sure you want to delete $name?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      deleteBirthday(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple[50],
      appBar: AppBar(
        title: const Text('🎂 Birthday Database'),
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
      ),

      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: birthdays.isEmpty
            ? const Center(
                child: Text(
                  "No birthdays found 😢\nAdd some from the calendar page!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
              )
            : Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      Colors.purple[100],
                    ),
                    columns: const [
                      DataColumn(
                        label: Text(
                          "ID",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Name",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Date",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                    rows: birthdays.map((row) {
                      return DataRow(
                        cells: [
                          DataCell(Text(row['id'].toString())),
                          DataCell(Text(row['name'])),
                          DataCell(
                            Text(
                              DateTime.parse(
                                row['date'],
                              ).toLocal().toString().split(' ')[0],
                            ),
                          ),
                        ],
                        onLongPress: () =>
                            confirmDelete(row['id'], row['name']),
                      );
                    }).toList(),
                  ),
                ),
              ),
      ),
    );
  }
}
