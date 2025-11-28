import 'package:final_project/models/accomplishment.dart';
import 'package:final_project/services/auth_service.dart';
import 'package:final_project/services/firestore_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show StatefulWidget, SnackBar, ScaffoldMessenger, Icons, MaterialPageRoute, IconButton, AppBar, Scaffold, InputDecoration, OutlineInputBorder, TextField, Theme, Divider, CircularProgressIndicator, Colors, ListTile, showDialog, AlertDialog, TextButton;
import 'package:intl/intl.dart';

import 'calendar_screen.dart';


class HomeScreen extends StatefulWidget {
  createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _accomplishmentController = TextEditingController();

  void _addAccomplishment() async {
    if (_accomplishmentController.text.trim().isEmpty) return;

    String userId = _authService.getCurrentUser()!.uid;

    try {
      await _firestoreService.addAccomplishment(
          userId,
          _accomplishmentController.text.trim(),
          null
      );

      _accomplishmentController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Accomplishment added!'))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}'))
      );
    }
  }

  void _signOut() async {
    await _authService.signOut();
  }

  Widget build(BuildContext context) {
    String userId = _authService.getCurrentUser()!.uid;
    DateTime today = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text('Today\'s Wins'),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CalendarScreen())
              );
            }
          ),

          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _signOut,
          )
        ]
      ),

      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _accomplishmentController,
                    decoration: InputDecoration(
                      hintText: 'What did you accomplish?',
                      border: OutlineInputBorder()
                    ),
                    onSubmitted: (_) => _addAccomplishment()
                  ),
                ),
                SizedBox(height: 16),

                IconButton(
                  icon: Icon(Icons.add_circle),
                  onPressed: _addAccomplishment,
                  iconSize: 40,
                  color: Theme.of(context).primaryColor,
                )
              ]
            )
          ),

          Divider(),

          Expanded(
            child: StreamBuilder<List<Accomplishment>> (
              stream: _firestoreService.getAccomplishmentsForDate(userId, today),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      'No accomplishments yet today. \nAdd your first win!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Colors.grey)
                    )
                  );
                }

                List <Accomplishment> accomplishments = snapshot.data!;

                return ListView.builder(
                  itemCount: accomplishments.length,
                  itemBuilder: (context, index) {
                    Accomplishment acc = accomplishments[index];
                    return ListTile(
                      leading: Icon(Icons.check_circle, color: Colors.green),
                      title: Text(acc.description),
                      subtitle: Text(
                        DateFormat('h: mm a').format(acc.timestamp)
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          bool? confirm = await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Delete Accomplishment?'),
                              content: Text('Are you sure?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: Text('Cancel')
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: Text('Delete')
                                )
                              ]
                            )
                          );

                          if (confirm == true) {
                            await _firestoreService.deleteAccomplishment(acc.id);
                          }
                        }
                      )
                    );
                  }
                );
              }
            )
          )
        ]
      )
    );



  }
}

