import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  File? _imageFile;
  String? _existingPhotoUrl;

  bool isLoading = false;
  bool isFetching = true;

  final User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // ================= LOAD =================
  Future<void> _loadUserData() async {
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .get();

      if (!doc.exists) return;

      final data = doc.data();

      if (!mounted) return;

      setState(() {
        _firstNameController.text = data?["firstName"] ?? "";
        _lastNameController.text = data?["lastName"] ?? "";
        _existingPhotoUrl = data?["photoUrl"];
      });
    } catch (_) {
      // silent fail
    } finally {
      if (mounted) setState(() => isFetching = false);
    }
  }

  // ================= IMAGE PICK =================
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final file = File(picked.path);

    final fileSize = await file.length();

    // ⚠️ MUST MATCH STORAGE RULE (2MB)
    if (fileSize > 2 * 1024 * 1024) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image must be less than 2MB")),
      );
      return;
    }

    setState(() => _imageFile = file);
  }

  // ================= FIREBASE STORAGE UPLOAD =================
  Future<String?> _uploadToFirebase(File imageFile) async {
    try {
      if (user == null) return null;

      final ref = FirebaseStorage.instance.ref().child(
        "profile_images/${user!.uid}/profile.jpg",
      );

      await ref.putFile(imageFile);

      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  // ================= SAVE =================
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() || user == null) return;

    setState(() => isLoading = true);

    try {
      String? photoUrl = _existingPhotoUrl;

      if (_imageFile != null) {
        final uploaded = await _uploadToFirebase(_imageFile!);

        if (uploaded != null) {
          photoUrl = uploaded;
        } else {
          showMessage("Image upload failed");
        }
      }

      await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .update({
            "firstName": _firstNameController.text.trim(),
            "lastName": _lastNameController.text.trim(),
            "photoUrl": photoUrl,
            "updatedAt": FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      showMessage("Profile updated successfully");

      Navigator.pop(context);
    } catch (_) {
      showMessage("Failed to update profile");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String? _nameValidator(String? value) {
    if (value == null || value.isEmpty) return "Required";
    if (value.length < 2) return "Too short";
    return null;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (isFetching) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // PROFILE IMAGE
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.blue.shade100,
                    backgroundImage: _imageFile != null
                        ? FileImage(_imageFile!)
                        : (_existingPhotoUrl != null
                              ? NetworkImage(_existingPhotoUrl!)
                              : null),
                    child: (_imageFile == null && _existingPhotoUrl == null)
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              TextFormField(
                controller: _firstNameController,
                validator: _nameValidator,
                decoration: const InputDecoration(
                  labelText: "First Name",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _lastNameController,
                validator: _nameValidator,
                decoration: const InputDecoration(
                  labelText: "Last Name",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveProfile,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Save Changes"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
