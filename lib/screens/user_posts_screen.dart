import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_case/core/constants/app_colors.dart';
import 'package:test_case/core/constants/view_state.dart';
import 'package:test_case/models/post.dart';
import 'package:test_case/providers/post_provider.dart';
import 'package:test_case/widgets/card/post_card.dart';
import 'package:test_case/widgets/dialogs/post_dialog.dart';
import 'package:test_case/widgets/headers/user_posts_header.dart';
import 'package:test_case/widgets/skeleton_widgets.dart';
import 'package:test_case/widgets/states/feedback_states.dart';

class UserPostsScreen extends StatefulWidget {
  final int userId;
  final String userName;

  const UserPostsScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<UserPostsScreen> createState() => _UserPostsScreenState();
}

class _UserPostsScreenState extends State<UserPostsScreen> {
  Timer? _shimmerTimer;
  bool _shimmerTimedOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostProvider>().fetchPosts(widget.userId);
      _shimmerTimer = Timer(const Duration(seconds: 10), () {
        if (mounted) setState(() => _shimmerTimedOut = true);
      });
    });
  }

  @override
  void dispose() {
    _shimmerTimer?.cancel();
    super.dispose();
  }

  void _retry() {
    setState(() => _shimmerTimedOut = false);
    _shimmerTimer?.cancel();
    context.read<PostProvider>().fetchPosts(widget.userId);
    _shimmerTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) setState(() => _shimmerTimedOut = true);
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.red : const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showPostDialog({Post? existingPost}) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => PostDialog(
        userId: widget.userId,
        existingPost: existingPost,
        onSuccess: (message) => _showSnack(message),
      ),
    );
  }

  void _confirmDelete(Post post) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.red.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.red,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Hapus Postingan?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tindakan ini tidak dapat dibatalkan.',
                style: TextStyle(fontSize: 13, color: AppColors.mutedText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFF1A1A1A),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await context.read<PostProvider>().deletePost(post.id!);
                        _showSnack('Postingan berhasil dihapus');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Hapus',
                        style: TextStyle(fontWeight: FontWeight.w700),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          verticalDirection: VerticalDirection.up,
          children: [
            Expanded(child: _buildBody()),
            UserPostsHeader(
              userId: widget.userId,
              userName: widget.userName,
              onBackPressed: () => Navigator.pop(context),
              onAddPressed: _showPostDialog,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<PostProvider>(
      builder: (context, provider, _) {
        if (provider.state == ViewState.loading && provider.posts.isEmpty) {
          if (_shimmerTimedOut) return TimeoutStateWidget(onRetry: _retry);
          return _buildShimmerGrid();
        }

        if (provider.state == ViewState.error && provider.posts.isEmpty) {
          return ErrorStateWidget(
            isNetworkError: provider.isNetworkError,
            errorMessage: provider.errorMessage,
            onRetry: () => provider.fetchPosts(widget.userId),
          );
        }

        if (provider.posts.isEmpty) {
          return _buildEmpty();
        }

        final posts = provider.posts;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Column(
            children: [
              const Divider(color: Color(0xFFDDDAD4), thickness: 1),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: (posts.length / 3).ceil(),
                  itemBuilder: (context, index) {
                    final int start = index * 3;
                    final bool hasSecond = start + 1 < posts.length;
                    final bool hasThird = start + 2 < posts.length;
                    
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: PostCard(
                                  post: posts[start],
                                  displayIndex: start + 1,
                                  onEdit: () => _showPostDialog(
                                    existingPost: posts[start],
                                  ),
                                  onDelete: () => _confirmDelete(posts[start]),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: hasSecond
                                    ? PostCard(
                                        post: posts[start + 1],
                                        displayIndex: start + 2,
                                        onEdit: () => _showPostDialog(
                                          existingPost: posts[start + 1],
                                        ),
                                        onDelete: () =>
                                            _confirmDelete(posts[start + 1]),
                                      )
                                    : const SizedBox(),
                              ),
                            ],
                          ),
                        ),
                        if (hasThird) ...[
                          const SizedBox(height: 12),
                          PostCard(
                            post: posts[start + 2],
                            displayIndex: start + 3,
                            onEdit: () =>
                                _showPostDialog(existingPost: posts[start + 2]),
                            onDelete: () => _confirmDelete(posts[start + 2]),
                          ),
                        ],
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShimmerGrid() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        children: [
          const Divider(color: Color(0xFFDDDAD4), thickness: 1),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: 2,
              itemBuilder: (context, index) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: const [
                          Expanded(child: PostCardSkeleton()),
                          SizedBox(width: 12),
                          Expanded(child: PostCardSkeleton()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const PostCardSkeleton(),
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.red.withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.article_outlined,
                size: 36,
                color: AppColors.red,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada postingan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tekan TAMBAH untuk membuat postingan pertama',
              style: TextStyle(fontSize: 13, color: AppColors.mutedText),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => _showPostDialog(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Tambah Postingan',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

