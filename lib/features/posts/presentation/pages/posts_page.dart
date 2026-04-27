import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/posts_cubit.dart';
import '../cubit/posts_state.dart';

class PostsPage extends StatelessWidget {
  const PostsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Posts')),
      body: BlocBuilder<PostsCubit, PostsState>(
        builder: (context, state) {
          if (state is PostsInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PostsLoaded) {
            final posts = state.posts;
            if (posts.isEmpty) {
              return const Center(child: Text('No posts yet.'));
            }
            return ListView.builder(
              itemCount: posts.length,
              itemBuilder: (_, i) {
                final post = posts[i];
                return ListTile(
                  title: Text(post['content'] ?? ''),
                  subtitle: Text(post['user_id'] ?? ''),
                );
              },
            );
          } else if (state is PostsError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<PostsCubit>().createTextPost("Hello world!");
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
