// lib/data/models/user_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid; // From Firebase Auth
  String name;
  String email;
  int age;
  double weight;
  double height;
  String gender;
  String fitnessLevel;
  String? profileImageUrl;
  Map<String, dynamic> healthMetrics;
  Map<String, dynamic> preferences;
  Timestamp createdAt;

  UserModel({
    required this.uid,
    required this.email,
    this.name = 'New User',
    this.age = 0,
    this.weight = 0.0,
    this.height = 0.0,
    this.gender = 'Not specified',
    this.fitnessLevel = 'Beginner',
    this.profileImageUrl,
    this.healthMetrics = const {},
    this.preferences = const {},
    required this.createdAt,
  });

  // Convert UserModel to a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'age': age,
      'weight': weight,
      'height': height,
      'gender': gender,
      'fitnessLevel': fitnessLevel,
      'profileImageUrl': profileImageUrl,
      'healthMetrics': healthMetrics,
      'preferences': preferences,
      'createdAt': createdAt,
    };
  }

  // Create a UserModel from a Firestore snapshot
  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    Map<String, dynamic> data = doc.data()!;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? 'New User',
      age: data['age'] ?? 0,
      weight: (data['weight'] ?? 0.0).toDouble(),
      height: (data['height'] ?? 0.0).toDouble(),
      gender: data['gender'] ?? 'Not specified',
      fitnessLevel: data['fitnessLevel'] ?? 'Beginner',
      profileImageUrl: data['profileImageUrl'],
      healthMetrics: Map<String, dynamic>.from(data['healthMetrics'] ?? {}),
      preferences: Map<String, dynamic>.from(data['preferences'] ?? {}),
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }
}
