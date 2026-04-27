import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/posts/presentation/cubit/posts_cubit.dart';
import 'features/posts/presentation/pages/feed_screen.dart';
import 'features/stories/presentation/cubit/stories_cubit.dart';
import 'features/stories/data/datasources/stories_remote_datasource.dart';
import 'features/stories/data/repositories/stories_repository_impl.dart';
import 'features/stories/domain/usecases/fetch_stories.dart';
import 'features/stories/domain/usecases/upload_story.dart';
import 'features/stories/domain/usecases/delete_story.dart';
import 'features/comments/presentation/cubit/comments_cubit.dart';
import 'features/comments/data/datasources/comments_remote_datasource.dart';
import 'features/comments/data/repositories/comments_repository_impl.dart';
import 'features/comments/domain/usecases/fetch_comments.dart';
import 'features/comments/domain/usecases/add_comment.dart';
import 'features/comments/domain/usecases/delete_comment.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://qyqhfxfclyotgetemhwq.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InF5cWhmeGZjbHlvdGdldGVtaHdxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY1MTA3ODgsImV4cCI6MjA4MjA4Njc4OH0.f7BuHsdXaQY8plEH-Tj3LnHPTlIY0E2ug6j0Wv62EJM',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ 1. Check if the user is already logged in
    final session = Supabase.instance.client.auth.currentSession;
    final isLoggedIn = session != null;

    return MultiBlocProvider(
      // ✅ 2. Provide Auth, Posts, and Stories Cubits globally
      // This ensures FeedScreen doesn't crash if it's the first screen
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => PostsCubit()),
        BlocProvider(
          create: (_) {
            // Setup stories dependencies
            final datasource = StoriesRemoteDatasource();
            final repository = StoriesRepositoryImpl(datasource);
            final fetchStories = FetchStories(repository);
            final uploadStory = UploadStory(repository);
            final deleteStory = DeleteStory(repository);

            return StoriesCubit(
              fetchStories: fetchStories,
              uploadStory: uploadStory,
              deleteStory: deleteStory,
            );
          },
        ),
        BlocProvider(
          create: (_) {
            // Setup comments dependencies
            final datasource = CommentsRemoteDatasource();
            final repository = CommentsRepositoryImpl(datasource);
            final fetchComments = FetchComments(repository);
            final addComment = AddComment(repository);
            final deleteComment = DeleteComment(repository);

            return CommentsCubit(
              fetchComments: fetchComments,
              addComment: addComment,
              deleteComment: deleteComment,
            );
          },
        ),
      ],
      child: MaterialApp(
        title: 'Connect App',
        debugShowCheckedModeBanner: false,
        // ✅ 3. Decide which screen to show on startup
        home: isLoggedIn ? const FeedScreen() : const LoginPage(),
      ),
    );
  }
}
