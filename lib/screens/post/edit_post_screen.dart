import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/post_model.dart';
import '../../providers/post_provider.dart';
import '../../core/validators.dart';

class EditPostScreen extends StatefulWidget {
  final PostModel post;
  const EditPostScreen({super.key, required this.post});

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  late final TextEditingController _content;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.post.title);
    _subtitle = TextEditingController(text: widget.post.subtitle);
    _content = TextEditingController(text: widget.post.content);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit post'), centerTitle: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [cs.surface, cs.tertiaryContainer.withOpacity(.35)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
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
                        minLines: 8,
                        maxLines: 16,
                        decoration: InputDecoration(
                          labelText: 'Content',
                          alignLabelWithHint: true,
                          prefixIcon: const Icon(Icons.notes_outlined),
                          filled: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        validator: notEmpty,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _loading
                            ? null
                            : () async {
                                if (!_form.currentState!.validate()) return;
                                setState(() => _loading = true);
                                await context.read<PostProvider>().update(
                                      id: widget.post.id,
                                      title: _title.text,
                                      subtitle: _subtitle.text,
                                      content: _content.text,
                                    );
                                await context
                                    .read<PostProvider>()
                                    .setTitleLower(widget.post.id, _title.text);
                                setState(() => _loading = false);
                                if (mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(const SnackBar(content: Text('Post updated')));
                                }
                              },
                        child: _loading
                            ? const SizedBox(
                                height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Save Changes'),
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
