import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ui/screens/dashboard_screen.dart';
import 'ui/screens/flashcards_screen.dart';
import 'ui/screens/lessons_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/study_screen.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/flashcard_viewmodel.dart';
import 'viewmodels/lesson_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CodeTutorApp());
}

class CodeTutorApp extends StatelessWidget {
  const CodeTutorApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provide ViewModels at root so screens stay reactive without setState
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>(create: (_) => AuthViewModel()),
        ChangeNotifierProvider<LessonViewModel>(create: (_) => LessonViewModel()),
        ChangeNotifierProvider<FlashcardViewModel>(create: (_) => FlashcardViewModel()),
      ],
      child: MaterialApp(
        title: 'CodeTutor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
          useMaterial3: true,
        ),
        home: const _RootGate(),
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = context.watch<AuthViewModel>().isLoggedIn;
    return isLoggedIn ? const MainShellScreen() : const LoginScreen();
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  // ValueNotifier handles bottom-tab switching without setState
  final ValueNotifier<int> _tabIndex = ValueNotifier<int>(0);

  static const List<Widget> _screens = <Widget>[
    DashboardScreen(),
    LessonsScreen(),
    FlashcardsScreen(),
    StudyScreen(),
  ];

  @override
  void dispose() {
    _tabIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _tabIndex,
      builder: (BuildContext context, int index, Widget? child) {
        return Scaffold(
          body: _screens[index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (int next) => _tabIndex.value = next,
            destinations: const <NavigationDestination>[
              NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Lessons'),
              NavigationDestination(icon: Icon(Icons.style_outlined), label: 'Cards'),
              NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Study'),
            ],
          ),
        );
      },
    );
  }
}