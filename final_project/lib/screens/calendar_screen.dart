import "package:final_project/models/accomplishment.dart";
import "package:final_project/services/auth_service.dart";
import "package:flutter/cupertino.dart";
import "package:flutter/material.dart";
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';



import "../services/firestore_service.dart";

class CalendarScreen extends StatefulWidget {
  createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();



  @override
  Widget build(BuildContext context) {
    String userId = _authService.getCurrentUser()!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text('Calendar View')
      ),
      body: StreamBuilder<List<Accomplishment>> (
        stream: _firestoreService.getAccomplishmentsForMonth(userId, _focusedDay),
        builder: (BuildContext context, AsyncSnapshot<List<Accomplishment>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          List<Accomplishment> accomplishments = snapshot.data ?? [];

          Map<DateTime, List<Accomplishment>> accomplishmentsByDate = {};

          for (var acc in accomplishments) {
            DateTime date = DateTime(
              acc.timestamp.year,
              acc.timestamp.month,
              acc.timestamp.day,
            );

            if (accomplishmentsByDate[date] == null) {
              accomplishmentsByDate[date] = [];
            }
            accomplishmentsByDate[date]!.add(acc);
          }

          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,

                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },

                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });

                },

                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },

                eventLoader: (day) {
                  DateTime dateKey = DateTime(day.year, day.month, day.day);
                  return accomplishmentsByDate[dateKey] ?? [];
                },

                calendarStyle: CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  )
                )


              ),

              SizedBox(height: 8),

              Divider(),

              Expanded(
                child: Builder(
                  builder: (context) {
                    DateTime selectedDateKey = DateTime(
                      _selectedDay.year,
                      _selectedDay.month,
                      _selectedDay.day,
                    );

                    List<Accomplishment> selectedDayAccomplishments = accomplishmentsByDate[selectedDateKey] ?? [];

                    if (selectedDayAccomplishments.isEmpty) {
                      return Center(
                        child: Text(
                          'No accomplishments on this day',
                          style: TextStyle(fontSize: 16, color: Colors.grey)
                        )
                      );

                    }

                    return ListView.builder(
                        itemCount: selectedDayAccomplishments.length,
                        itemBuilder: (context, index) {
                          Accomplishment acc = selectedDayAccomplishments[index];

                          return ListTile(
                            leading: Icon(Icons.check_circle, color: Colors.green),
                            title: Text(acc.description),
                            subtitle: Text(
                              DateFormat('h: mm a').format(acc.timestamp)
                            )
                          );
                        }
                    );
                  }
                )
              )
            ],
          );

        },
      )
    );

    throw UnimplementedError();
  }


}