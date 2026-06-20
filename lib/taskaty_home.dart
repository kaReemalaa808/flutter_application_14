import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';

class TaskatyHome extends StatefulWidget {
  const TaskatyHome({super.key});

  @override
  State<TaskatyHome> createState() => _TaskatyHomeState();
}

class _TaskatyHomeState extends State<TaskatyHome> {
  final Box taskBox = Hive.box('taskBox');
  final Box doneBox = Hive.box('doneBox');
  final Box userBox = Hive.box('userBox');

  final TextEditingController _taskController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      userBox.put('profileImage', pickedFile.path);
      setState(() {});
    }
  }

  void _addTask(String task) {
    if (task.trim().isNotEmpty) {
      taskBox.add(task.trim());
      _taskController.clear();
      Navigator.pop(context);
    }
  }

  void _markTaskAsDone(int index, String task) {
    doneBox.add(task);
    taskBox.deleteAt(index);
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String? profileImage = userBox.get('profileImage');

    return Scaffold(
      backgroundColor: Colors.grey[200],

      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text("Taskaty", style: TextStyle(color: Colors.white)),
        actions: [
          GestureDetector(
            onTap: _pickImage,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: profileImage != null
                    ? FileImage(File(profileImage))
                    : null,
                child: profileImage == null
                    ? const Icon(Icons.person, color: Colors.grey)
                    : null,
              ),
            ),
          ),
        ],
      ),

      body: ValueListenableBuilder(
        valueListenable: Hive.box('taskBox').listenable(),
        builder: (context, _, __) {
          return ValueListenableBuilder(
            valueListenable: Hive.box('doneBox').listenable(),
            builder: (context, _, __) {
              if (taskBox.isEmpty && doneBox.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        'animations/Turkey Power Walk.json',
                        width: 220,
                        height: 220,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.task_alt,
                            size: 120,
                            color: Colors.blue,
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "No Tasks Yet",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.all(15),
                children: [
                  if (taskBox.isNotEmpty)
                    const Text(
                      "Tasks",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  if (taskBox.isNotEmpty) const SizedBox(height: 10),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: taskBox.length,
                    itemBuilder: (context, index) {
                      final task = taskBox.getAt(index);

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ListTile(
                          leading: GestureDetector(
                            onTap: () {
                              _markTaskAsDone(index, task);
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.grey,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),

                          title: Text(
                            task,
                            style: const TextStyle(fontSize: 18),
                          ),

                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              taskBox.deleteAt(index);
                            },
                          ),
                        ),
                      );
                    },
                  ),

                  if (doneBox.isNotEmpty) const SizedBox(height: 20),

                  if (doneBox.isNotEmpty)
                    const Text(
                      "Done",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  if (doneBox.isNotEmpty) const SizedBox(height: 10),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: doneBox.length,
                    itemBuilder: (context, index) {
                      final doneTask = doneBox.getAt(index);

                      return Card(
                        child: ListTile(
                          leading: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),

                          title: Text(
                            doneTask,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),

                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              doneBox.deleteAt(index);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            builder: (context) {
              return Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Add New Task",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      controller: _taskController,
                      decoration: InputDecoration(
                        hintText: "Enter your task",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          _addTask(_taskController.text);
                        },
                        child: const Text("Add Task"),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
