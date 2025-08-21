import 'dart:convert';
import 'package:uuid/uuid.dart';

class Task {
  final String id;
  final String title;
  final bool done;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.done,
    required this.createdAt,
  });

  factory Task.create(String title) => Task(
        id: const Uuid().v4(),
        title: title,
        done: false,
        createdAt: DateTime.now(),
      );

  Task copyWith({String? id, String? title, bool? done, DateTime? createdAt}) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'],
        title: json['title'],
        done: json['done'],
        createdAt: DateTime.parse(json['createdAt']),
      );

  @override
  String toString() => jsonEncode(toJson());
}