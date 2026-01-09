// lib/presentation/view_models/profile_view_model.dart

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:inshapeAi/data/services/firebase_service.dart';
import 'package:inshapeAi/data/services/cloudinary_service.dart';

// ✅ FIX: Import path theek kiya gaya hai taake koi confusion na ho.
import 'package:inshapeAi/data/models/user_model.dart';

class ProfileViewModel extends ChangeNotifier {
  final String? _uid;
  final FirebaseService _firebaseService = FirebaseService();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  UserModel? _user;
  UserModel? get user => _user;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  StreamSubscription<UserModel?>? _userSubscription;

  ProfileViewModel(this._uid) {
    if (_uid != null && _uid!.isNotEmpty) {
      _listenToUserProfile();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _listenToUserProfile() {
    _setLoading(true);
    _userSubscription?.cancel();
    _userSubscription = _firebaseService.getUserProfileStream(_uid!).listen((userModel) {
      _user = userModel;
      if (_isLoading) _setLoading(false);
      notifyListeners();
    });
  }

  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (_user == null) return;
    _setLoading(true);

    _user!.name = data['name'] ?? _user!.name;
    _user!.age = data['age'] ?? _user!.age;
    _user!.height = double.tryParse(data['height'].toString()) ?? _user!.height;
    _user!.weight = double.tryParse(data['weight'].toString()) ?? _user!.weight;
    _user!.fitnessLevel = data['goal'] ?? _user!.fitnessLevel;

    await _firebaseService.updateUserProfile(_user!);
    _setLoading(false);
  }

  Future<void> uploadProfileImage(File imageFile) async {
    if (_uid == null || _user == null) return;
    _setLoading(true);

    // ✅ FIX: Ab yeh 'uploadImage' function ko call kar raha hai
    final imageUrl = await _cloudinaryService.uploadImage(imageFile, publicId: _uid);
    if (imageUrl != null) {
      _user!.profileImageUrl = imageUrl;
      await _firebaseService.updateUserProfile(_user!);
    }
    _setLoading(false);
  }

  // ✅ NEW: File/Document upload ka function add kiya gaya hai
  Future<String?> uploadDocument(File file) async {
    if (_uid == null) return null;
    _setLoading(true);

    // Naya function jo documents ke liye banaya hai
    final fileUrl = await _cloudinaryService.uploadDocument(file, publicId: 'doc_${_uid}_${DateTime.now().millisecondsSinceEpoch}');

    if (fileUrl != null) {
      // Aap is URL ko user ke profile mein ek list mein save kar sakte hain
      // For now, we just return the URL
      print('Document uploaded to: $fileUrl');
    }

    _setLoading(false);
    return fileUrl;
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}
