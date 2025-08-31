import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show ImagePicker, ImageSource, XFile;
import 'package:provider/provider.dart';
import '../../providers/post_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/storage_service.dart';
import '../../core/validators.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _subtitle = TextEditingController();
  final _content = TextEditingController();
  String? _coverUrl;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user!;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New post'), centerTitle: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [cs.surface, cs.primaryContainer.withOpacity(.3)],
            begin: Alignment.bottomRight,
            end: Alignment.topLeft,
          ),
        ),
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _CoverPicker(
                url: _coverUrl,
                onPick: (file) async {
                  final path = 'covers/${user.uid}/${DateTime.now().millisecondsSinceEpoch}.jpg';
                  final url = await StorageService().uploadImage(file, path);
                  setState(() => _coverUrl = url);
                },
                onRemove: () => setState(() => _coverUrl = null),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _title,
                        decoration: InputDecoration(
                          labelText: 'Title',
                          prefixIcon: const Icon(Icons.title),
                          filled: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        validator: notEmpty,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _subtitle,
                        decoration: InputDecoration(
                          labelText: 'Subtitle',
                          prefixIcon: const Icon(Icons.short_text),
                          filled: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        validator: notEmpty,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _content,
                        decoration: InputDecoration(
                          labelText: 'Content (markdown/plain)',
                          alignLabelWithHint: true,
                          prefixIcon: const Icon(Icons.notes),
                          filled: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        minLines: 8,
                        maxLines: 16,
                        validator: notEmpty,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _loading
                            ? null
                            : () async {
                                if (!_form.currentState!.validate()) return;
                                setState(() => _loading = true);
                                final id = await context.read<PostProvider>().create(
                                      title: _title.text,
                                      subtitle: _subtitle.text,
                                      content: _content.text,
                                      cover: _coverUrl,
                                    );
                                await context.read<PostProvider>().setTitleLower(id, _title.text);
                                if (mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(const SnackBar(content: Text('Post created')));
                                }
                              },
                        icon: _loading
                            ? const SizedBox(
                                height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.publish_outlined),
                        label: const Text('Publish'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverPicker extends StatelessWidget {
  final String? url;
  final Future<void> Function(File file) onPick;
  final VoidCallback onRemove;

  const _CoverPicker({required this.url, required this.onPick, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Ink(
      height: 200,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        image: url == null ? null : DecorationImage(image: NetworkImage(url!), fit: BoxFit.cover),
        gradient: url == null
            ? LinearGradient(
                colors: [cs.secondaryContainer.withOpacity(.35), cs.surface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () async {
          final XFile? picked =
              await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
          if (picked != null) await onPick(File(picked.path));
        },
        child: Stack(
          children: [
            if (url == null)
              const Center(
                child: Icon(Icons.add_a_photo, size: 42),
              )
            else
              Positioned(
                right: 8,
                top: 8,
                child: IconButton.filled(
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
