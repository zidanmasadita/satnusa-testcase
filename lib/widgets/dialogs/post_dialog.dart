import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_case/core/constants/app_colors.dart';
import 'package:test_case/models/post.dart';
import 'package:test_case/providers/post_provider.dart';

class PostDialog extends StatefulWidget {
  final int userId;
  final Post? existingPost;
  final Function(String) onSuccess;

  const PostDialog({
    super.key,
    required this.userId,
    this.existingPost,
    required this.onSuccess,
  });

  @override
  State<PostDialog> createState() => _PostDialogState();
}

class _PostDialogState extends State<PostDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  final _formKey = GlobalKey<FormState>();

  bool get _isEdit => widget.existingPost != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existingPost?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.existingPost?.body ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: AppColors.mutedText,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF1A1A1A), width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF1A1A1A), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.darkText, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.red, width: 1.2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<PostProvider>();
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();

    Navigator.pop(context);

    if (_isEdit) {
      await provider.updatePost(
        Post(
          id: widget.existingPost!.id,
          userId: widget.existingPost!.userId,
          title: title,
          body: body,
        ),
      );
      widget.onSuccess('Postingan berhasil diperbarui');
    } else {
      await provider.createPost(
        Post(userId: widget.userId, title: title, body: body),
      );
      widget.onSuccess('Postingan berhasil ditambahkan');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEdit ? 'Edit Postingan' : 'Tambah Postingan',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleCtrl,
                style: const TextStyle(fontSize: 14, color: AppColors.darkText),
                decoration: _inputDecoration('Judul'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Judul wajib diisi'
                    : null,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _bodyCtrl,
                style: const TextStyle(fontSize: 14, color: AppColors.darkText),
                decoration: _inputDecoration('Isi postingan'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Isi wajib diisi' : null,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF1A1A1A),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFF1A1A1A),
                            offset: Offset(3, 3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: _isEdit
                            ? const Color(0xFF1565C0)
                            : AppColors.red,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF1A1A1A),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFF1A1A1A),
                            offset: Offset(3, 3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: TextButton(
                        onPressed: _submit,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          _isEdit ? 'Simpan' : 'Tambah',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
