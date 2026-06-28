import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_case/core/constants/app_colors.dart';
import 'package:test_case/core/constants/view_state.dart';
import 'package:test_case/providers/user_provider.dart';
import 'package:test_case/screens/user_posts_screen.dart';
import 'package:test_case/widgets/card/featured_user_card.dart';
import 'package:test_case/widgets/card/user_card.dart';
import 'package:test_case/widgets/skeleton_widgets.dart';
import 'package:test_case/widgets/states/feedback_states.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  Timer? _shimmerTimer;
  bool _shimmerTimedOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUsers();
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
    context.read<UserProvider>().fetchUsers();
    _shimmerTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) setState(() => _shimmerTimedOut = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          verticalDirection: VerticalDirection.up,
          children: [
            Expanded(child: _buildBody()),
            _buildHeader(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<UserProvider>(
      builder: (context, provider, _) {
        final count = provider.state == ViewState.success
            ? provider.users.length
            : 0;
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            color: AppColors.red,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF1A1A1A), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF1A1A1A),
                offset: Offset(4, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DIREKTORI',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withAlpha(190),
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'PENGGUNA',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    count > 0 ? '$count' : '—',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  Text(
                    'AKUN',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withAlpha(190),
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    return Consumer<UserProvider>(
      builder: (context, provider, _) {
        final isLoading =
            provider.state == ViewState.loading ||
            provider.state == ViewState.idle;

        if (!isLoading && _shimmerTimer?.isActive == true) {
          _shimmerTimer?.cancel();
        }

        if (isLoading) {
          if (_shimmerTimedOut) return TimeoutStateWidget(onRetry: _retry);
          return _buildShimmerList();
        }

        if (provider.state == ViewState.error) {
          return ErrorStateWidget(
            isNetworkError: provider.isNetworkError,
            errorMessage: provider.errorMessage,
            onRetry: _retry,
          );
        }

        if (provider.users.isEmpty) {
          return _buildEmpty();
        }

        final users = provider.users;
        final featured = users.first;
        final rest = users.skip(1).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            FeaturedUserCard(
              user: featured,
              onTap: () => _navigateToPosts(featured.id!, featured.name),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              padding: const EdgeInsets.only(bottom: 12),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemCount: rest.length,
              itemBuilder: (context, i) {
                final user = rest[i];
                return UserCard(
                  user: user,
                  index: i + 2,
                  onTap: () => _navigateToPosts(user.id!, user.name),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildShimmerList() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const FeaturedUserCardSkeleton(),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.95,
          ),
          itemCount: 6,
          itemBuilder: (_, _) => const UserCardSkeleton(),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.people_outline_rounded,
            size: 64,
            color: AppColors.mutedText,
          ),
          const SizedBox(height: 16),
          const Text(
            'Tidak ada pengguna',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToPosts(int userId, String userName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserPostsScreen(userId: userId, userName: userName),
      ),
    );
  }
}
