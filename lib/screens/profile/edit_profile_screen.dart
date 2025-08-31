import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show ImagePicker, ImageSource, XFile;
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../providers/user_provider.dart';
import '../../services/storage_service.dart';
import '../../core/validators.dart';


class EditProfileScreen extends StatefulWidget {
  final AppUser user;
  const EditProfileScreen({super.key, required this.user});


  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}


class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  String? _photoUrl;
  bool _saving = false;


  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.user.name);
    _photoUrl = widget.user.photoUrl;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: InkWell(
                onTap: () async {
                  final XFile? picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
                  if (picked != null) {
                    final path = 'avatars/${widget.user.uid}.jpg';
                    final url = await StorageService().uploadImage(File(picked.path), path);
                    setState(() => _photoUrl = url);
                  }
                },
                borderRadius: BorderRadius.circular(48),
                child: CircleAvatar(
                  radius: 48,
                  backgroundImage: _photoUrl == null ? null : NetworkImage(_photoUrl!),
                  child: _photoUrl == null ? const Icon(Icons.add_a_photo, size: 28) : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Name'), validator: notEmpty),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      if (!_form.currentState!.validate()) return;
                      setState(() => _saving = true);
                      await context.read<UserProvider>().updateProfile(
                            widget.user.uid,
                            name: _name.text.trim(),
                            photoUrl: _photoUrl,
                          );
                      if (mounted) {
                        setState(() => _saving = false);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
                      }
                    },
              child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save changes'),
            )
          ],
        ),
      ),
    );
  }
}


