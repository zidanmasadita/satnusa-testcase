import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:test_case/models/user.dart';
import 'package:test_case/models/post.dart';
import 'package:test_case/widgets/card/featured_user_card.dart';
import 'package:test_case/widgets/card/user_card.dart';
import 'package:test_case/widgets/card/post_card.dart';

final _dummyUser = User(
  id: 0,
  name: 'Lorem ipsum',
  email: 'Lorem ipsum@',
  company: 'lorem ipsum',
);

final _dummyPost = Post(
  id: 0,
  userId: 0,
  title: 'lorem ipsum dolor sit amet',
  body: 'lorem ipsum dolor sit amet dolor sit amet lorem lorem ipsum dolor sit amet dolor sit amet lorem lorem ipsum dolor sit amet dolor sit amet lorem',
);

class FeaturedUserCardSkeleton extends StatelessWidget {
  const FeaturedUserCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: FeaturedUserCard(
        user: _dummyUser,
        onTap: () {},
      ),
    );
  }
}

class UserCardSkeleton extends StatelessWidget {
  const UserCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: UserCard(
        user: _dummyUser,
        index: 1,
        onTap: () {},
      ),
    );
  }
}

class PostCardSkeleton extends StatelessWidget {
  const PostCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: PostCard(
        post: _dummyPost,
        displayIndex: 1,
        onEdit: () {},
        onDelete: () {},
      ),
    );
  }
}
