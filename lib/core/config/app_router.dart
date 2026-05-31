import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/trips/screens/trip_create_screen.dart';
import '../../features/trips/screens/trip_detail_screen.dart';
import '../../features/feed/screens/feed_screen.dart';
import '../../features/feed/screens/post_create_screen.dart';
import '../../features/stories/screens/story_viewer_screen.dart';
import '../../features/stories/screens/story_create_screen.dart';
import '../../features/expenses/screens/expenses_screen.dart';
import '../../features/expenses/screens/add_expense_screen.dart';
import '../../features/expenses/screens/settlements_screen.dart';
import '../../features/vault/screens/vault_screen.dart';
import '../../features/itinerary/screens/itinerary_screen.dart';
import '../../features/itinerary/screens/add_activity_screen.dart';
import '../../features/notes/screens/notes_screen.dart';
import '../../features/notes/screens/note_editor_screen.dart';
import '../../features/maps/screens/map_memories_screen.dart';
import '../../features/crew/screens/crew_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final isAuthenticated = session != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc.startsWith('/auth') || loc == '/onboarding';
      
      if (!isAuthenticated && !isAuthRoute) return '/onboarding';
      if (isAuthenticated && isAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/auth/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/auth/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/auth/otp', builder: (_, __) => const OtpScreen()),
      
      // Main shell with bottom nav
      GoRoute(
        path: '/',
        builder: (_, __) => const MainShell(initialIndex: 0),
      ),
      GoRoute(
        path: '/explore',
        builder: (_, __) => const MainShell(initialIndex: 1),
      ),
      GoRoute(
        path: '/trips',
        builder: (_, __) => const MainShell(initialIndex: 2),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, __) => const MainShell(initialIndex: 3),
      ),
      
      GoRoute(path: '/trip/create', builder: (_, __) => const TripCreateScreen()),
      
      GoRoute(
        path: '/trip/:id',
        builder: (_, state) => TripDetailScreen(tripId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'feed',
            builder: (_, state) => FeedScreen(tripId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'create',
                builder: (_, state) => PostCreateScreen(tripId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'stories',
            builder: (_, state) => StoryViewerScreen(tripId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'create',
                builder: (_, state) => StoryCreateScreen(tripId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'expenses',
            builder: (_, state) => ExpensesScreen(tripId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_, state) => AddExpenseScreen(tripId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'settlements',
                builder: (_, state) => SettlementsScreen(tripId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'vault',
            builder: (_, state) => VaultScreen(tripId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'itinerary',
            builder: (_, state) => ItineraryScreen(tripId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_, state) => AddActivityScreen(tripId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'notes',
            builder: (_, state) => NotesScreen(tripId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'editor',
                builder: (_, state) => NoteEditorScreen(tripId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'map',
            builder: (_, state) => MapMemoriesScreen(tripId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'crew',
            builder: (_, state) => CrewScreen(tripId: state.pathParameters['id']!),
          ),
        ],
      ),
      
      GoRoute(path: '/profile/edit', builder: (_, __) => const EditProfileScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  );
});
