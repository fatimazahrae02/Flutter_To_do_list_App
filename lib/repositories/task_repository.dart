import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import '../services/firebase_service.dart';

class TaskRepository {
  final FirebaseService firebase;
  TaskRepository(this.firebase);

  String get _uid {
    final u = firebase.currentUser;
    if (u == null) throw StateError('User not logged in');
    return u.uid;
  }

  Stream<List<TaskModel>> watchTasks() {
    return firebase
        .userTasksRef(_uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((d) => TaskModel.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<void> addTask(TaskModel task) async {
    await firebase.userTasksRef(_uid).add(task.toMap());
  }

  Future<void> updateTask(TaskModel task) async {
    await firebase.userTasksRef(_uid).doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String taskId) async {
    await firebase.userTasksRef(_uid).doc(taskId).delete();
  }

  Future<void> toggleDone(TaskModel task) async {
    await firebase.userTasksRef(_uid).doc(task.id).update({'done': !task.done});
  }
}
