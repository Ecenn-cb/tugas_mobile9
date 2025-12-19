import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _todoController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  void _addTodo() {
    final user = _auth.currentUser;
    if (user != null && _todoController.text.isNotEmpty) {
      _firestore.collection('users').doc(user.uid).collection('list_tugas').add(
        {'tugas': _todoController.text,
         'createdAt': Timestamp.now(),
         'status': false},
      );
      _todoController.clear();
    }
  }



  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: Text('Todo List'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          //list tugas
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('users')
                  .doc(user?.uid)
                  .collection('list_tugas')
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return ListTile(
                      leading: Checkbox(
                        value: doc['status'], 
                        onChanged: (value) {
                          doc.reference.update({
                            'status':value,
                          });
                        },
                      ),
                      title: Text(
                        doc['tugas'],
                        style: TextStyle(
                          decoration: doc['status'] ? TextDecoration.lineThrough : TextDecoration.none,
                        ),
                      ),
                      trailing: IconButton(
                        onPressed: () => doc.reference.delete(),
                        icon: Icon(Icons.delete, color: Colors.red),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          //inputan
          Padding(
            padding: EdgeInsets.all(8),
            child: Row(
              children: [
                //textfield
                Expanded(
                  child: TextField(
                    controller: _todoController,
                    decoration: InputDecoration(
                      hintText: 'Masukkan Tugas Baru',
                    ),
                  ),
                ),
                //iconButton
                IconButton(
                  onPressed: _addTodo,
                  icon: Icon(Icons.add_circle, size: 40),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}