import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/remote/firebase_sync_service.dart';
import 'data/repositories/flashcard_repository.dart';
import 'presentation/screens/card_editor_screen.dart';
import 'presentation/screens/decks_screen.dart';
import 'presentation/screens/language_notes_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/study_screen.dart';
import 'presentation/screens/sync_status_screen.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/flashcard_viewmodel.dart';

const String kActiveUserId = 'demo_user';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CodeTutorApp());
}

class CodeTutorApp extends StatelessWidget {
  const CodeTutorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => AuthViewModel(),
        ),
        Provider<FirebaseSyncService>(
          create: (_) => FirebaseSyncService(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        ProxyProvider<FirebaseSyncService, FlashcardRepository>(
          update: (_, syncService, __) => FlashcardRepository(
            firebaseSync: syncService,
          ),
        ),
        ChangeNotifierProxyProvider<FlashcardRepository, FlashcardViewModel>(
          create: (_) => FlashcardViewModel(),
          update: (_, repository, previous) =>
          previous ?? FlashcardViewModel(repository: repository),
        ),
      ],
      child: MaterialApp(
        title: 'Code Tutor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        routes: {
          '/notes': (_) => const LanguageNotesScreen(
            initialLanguageId: 'java',
            userId: kActiveUserId,
          ),
          '/study': (_) => const StudyScreen(),
          '/sync': (_) => const SyncStatusScreen(userId: kActiveUserId),
        },
        // Show the login screen until AuthViewModel reports a successful login.
        home: Consumer<AuthViewModel>(
          builder: (context, auth, _) {
            if (!auth.isLoggedIn) {
              return const LoginScreen();
            }
            return Builder(
              builder: (navContext) => DecksScreen(
                userId: kActiveUserId,
                onOpenLanguageNotes: () {
                  Navigator.of(navContext).pushNamed('/notes');
                },
                onOpenAddCard: () async {
                  final saved = await Navigator.of(navContext).push<bool>(
                    MaterialPageRoute(
                      builder: (_) =>
                      const CardEditorScreen(userId: kActiveUserId),
                    ),
                  );
                  if (saved == true && navContext.mounted) {
                    await navContext.read<FlashcardViewModel>().loadFlashcards();
                  }
                },
                onOpenEditCard: (card) async {
                  final saved = await Navigator.of(navContext).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => CardEditorScreen(
                        initialCard: card,
                        userId: kActiveUserId,
                      ),
                    ),
                  );
                  if (saved == true && navContext.mounted) {
                    await navContext.read<FlashcardViewModel>().loadFlashcards();
                  }
                },
                onOpenStudyMode: () {
                  Navigator.of(navContext).pushNamed('/study');
                },
                onOpenSyncStatus: () {
                  Navigator.of(navContext).pushNamed('/sync');
                },
              ),
            );
          },
        ),
      ),
    );
  }
}