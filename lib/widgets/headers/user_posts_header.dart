import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_case/core/constants/app_colors.dart';
import 'package:test_case/providers/post_provider.dart';
import 'package:test_case/providers/user_provider.dart';

class UserPostsHeader extends StatelessWidget {
  final int userId;
  final String userName;
  final VoidCallback onBackPressed;
  final VoidCallback onAddPressed;

  const UserPostsHeader({
    super.key,
    required this.userId,
    required this.userName,
    required this.onBackPressed,
    required this.onAddPressed,
  });

  String get _initials {
    final parts = userName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    if (parts.first.length >= 2) {
      return parts.first.substring(0, 2).toUpperCase();
    }
    return parts.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final user =
            userProvider.users.where((u) => u.id == userId).firstOrNull;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: const Color(0xFF1A1A1A), width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFF1A1A1A),
                      offset: Offset(4, 4),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: AppColors.avatarBgAt(0),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(14),
                          bottomLeft: Radius.circular(14),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _initials,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.avatarTextAt(0),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '@${userName.split(' ').first.toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.mutedText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              userName.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (user != null) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.lock_outline_rounded,
                                      size: 11, color: AppColors.mutedText),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      user.company,
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.mutedText),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Consumer<PostProvider>(
                builder: (context, postProvider, _) {
                  final count = postProvider.posts.length;
                  return Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: const Color(0xFF1A1A1A), width: 1.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF1A1A1A),
                              offset: Offset(4, 4),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.article_outlined,
                                size: 20, color: AppColors.darkText),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$count',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkText,
                                    height: 1,
                                  ),
                                ),
                                const Text(
                                  'POSTINGAN',
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.mutedText,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: onBackPressed,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: const Color(0xFF1A1A1A), width: 1.5),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF1A1A1A),
                                offset: Offset(4, 4),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.chevron_left_rounded,
                                  size: 18, color: AppColors.darkText),
                              Text(
                                'KEMBALI',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkText,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: onAddPressed,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.red,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: const Color(0xFF1A1A1A), width: 1.5),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF1A1A1A),
                                offset: Offset(4, 4),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.add_rounded,
                                  size: 18, color: Colors.white),
                              SizedBox(width: 6),
                              Text(
                                'TAMBAH',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
