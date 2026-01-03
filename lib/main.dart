import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  runApp(const CalendarApp());
}

/// ГЛАВНОЕ ПРИЛОЖЕНИЕ

class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Календарь',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const CalendarPage(),
    );
  }
}

/// ЭКРАН КАЛЕНДАРЯ

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  /// выбранный день
  DateTime _selectedDay = DateTime.now();

  /// текущий месяц
  DateTime _focusedDay = DateTime.now();

  /// события
  final Map<DateTime, List<String>> _events = {};

  /// события выбранного дня
  List<String> _getEventsForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _events[key] ?? [];
  }

  /// добавление события
  void _addEvent() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Новое событие'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Название события',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final key = DateTime(
                  _selectedDay.year,
                  _selectedDay.month,
                  _selectedDay.day,
                );

                setState(() {
                  _events.putIfAbsent(key, () => []);
                  _events[key]!.add(controller.text);
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final events = _getEventsForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('📅 Календарь'),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addEvent,
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          /// КАЛЕНДАРЬ
          TableCalendar(
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2030),
            focusedDay: _focusedDay,

            /// ГЛАВНОЕ УСЛОВИЕ ВЫБОРА ДНЯ
            selectedDayPredicate: (day) {
              return isSameDay(day, _selectedDay);
            },

            /// ОБНОВЛЕНИЕ ВЫБРАННОГО ДНЯ
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },

            eventLoader: _getEventsForDay,

            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.blueAccent,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.deepPurple,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),

          const SizedBox(height: 12),

     
     /// ТЕКУЩАЯ ДАТА
          Text(
            'Выбрано: '
            '${_selectedDay.day}.${_selectedDay.month}.${_selectedDay.year}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          /// СОБЫТИЯ
          Expanded(
            child: events.isEmpty
                ? const Center(
                    child: Text('Событий нет'),
                  )
                : ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (_, index) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.event),
                        title: Text(events[index]),
                        trailing: GestureDetector(
                          child: Icon(Icons.delete, ),
                          onTap: (){setState(() {
                            events.removeAt(index);
                          });
                            
                          },
                          ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
