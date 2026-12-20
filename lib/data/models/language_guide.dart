class LanguageGuide {
  final String id;
  final String name;
  final String emoji;
  final String assetPath;
  final String summary;
  final String officialUrl;
  final String sampleCode;
  final String outputText;
  final List<String> features;
  final List<String> uses;
  final List<String> advantages;

  const LanguageGuide({
    required this.id,
    required this.name,
    required this.emoji,
    required this.assetPath,
    required this.summary,
    required this.officialUrl,
    required this.sampleCode,
    required this.outputText,
    required this.features,
    required this.uses,
    required this.advantages,
  });
}

const List<LanguageGuide> kLanguageGuides = [
  LanguageGuide(
    id: 'dart',
    name: 'Dart',
    emoji: '🎯',
    assetPath: 'assets/images/dart.png',
    summary:
    'Dart is a client-optimized, object-oriented programming language developed by Google for building fast apps across mobile, desktop, and web, especially with Flutter.',
    officialUrl: 'https://dart.dev/language',
    sampleCode: "void main() {\n  print('Hello, World!');\n}",
    outputText: 'Hello, World!',
    features: [
      'Sound Null Safety: Prevents null reference errors at compile time.',
      'Async & Streams: Built-in Future, async/await, and reactive streams.',
      'Dual Compilation: Fast JIT during development and native AOT for release.',
      'Object-Oriented: Everything is an object with clean class and mixin support.',
    ],
    uses: [
      'Flutter Android and iOS mobile applications.',
      'Cross-platform desktop and web interfaces.',
      'Command-line tools and backend workers.',
    ],
    advantages: [
      'Instant hot reload during UI work.',
      'Single language for UI layout and business logic.',
      'Predictable performance and strong tooling.',
    ],
  ),
  LanguageGuide(
    id: 'java',
    name: 'Java',
    emoji: '☕',
    assetPath: 'assets/images/java.png',
    summary:
    'Java is a high-level, object-oriented programming language developed by Sun Microsystems in 1995. It is widely used for desktop, mobile, web, and enterprise software.',
    officialUrl: 'https://dev.java/learn/',
    sampleCode:
    'public class Main {\n    public static void main(String[] args) {\n        System.out.println("Hello, World!");\n    }\n}',
    outputText: 'Hello, World!',
    features: [
      'Platform Independent: Runs across systems via the Java Virtual Machine (JVM).',
      'Object-Oriented: Organizes code using classes, inheritance, and interfaces.',
      'Secure: Bytecode verification and controlled runtime permissions.',
      'Robust: Strong typing, exception handling, and garbage collection.',
      'Multithreaded: Built-in concurrency for parallel tasks.',
    ],
    uses: [
      'Android application development.',
      'Web applications and REST APIs.',
      'Desktop software.',
      'Banking and business systems.',
      'Enterprise applications.',
    ],
    advantages: [
      'Easier to learn than many low-level languages.',
      'Reusable code across modules and teams.',
      'Large developer community.',
      'Cross-platform compatibility.',
      'Strong library and framework support.',
    ],
  ),
  LanguageGuide(
    id: 'python',
    name: 'Python',
    emoji: '🐍',
    assetPath: 'assets/images/python.png',
    summary:
    'Python is a high-level, interpreted programming language focused on readability, clean syntax, and fast development.',
    officialUrl: 'https://docs.python.org/3/tutorial/',
    sampleCode:
    'def main():\n    print("Hello, World!")\n\nif __name__ == "__main__":\n    main()',
    outputText: 'Hello, World!',
    features: [
      'Readable Syntax: Uses indentation instead of braces to structure blocks.',
      'Dynamically Typed: Rapid prototyping without verbose type boilerplate.',
      'Batteries Included: Large standard library for files, math, and networking.',
      'Multi-Paradigm: Supports procedural, OOP, and functional styles.',
    ],
    uses: [
      'Data science, analytics, and machine learning.',
      'Automation and DevOps scripts.',
      'Web backends and APIs.',
      'Educational programming.',
    ],
    advantages: [
      'Gentle learning curve for beginners.',
      'Short development cycles.',
      'Massive third-party package ecosystem.',
    ],
  ),
  LanguageGuide(
    id: 'kotlin',
    name: 'Kotlin',
    emoji: '🟣',
    assetPath: 'assets/images/kotlin.png',
    summary:
    'Kotlin is a modern, statically typed programming language created by JetBrains that runs on the JVM and is Google\'s preferred language for Android development.',
    officialUrl: 'https://kotlinlang.org/docs/getting-started.html',
    sampleCode: 'fun main() {\n    println("Hello, World!")\n}',
    outputText: 'Hello, World!',
    features: [
      'Null Safety: Distinguishes nullable (String?) and non-nullable (String) types.',
      'Concise Constructs: Data classes, sealed classes, and extension functions.',
      'Coroutines: Lightweight asynchronous programming.',
      'Interoperability: Calls Java libraries and code seamlessly.',
    ],
    uses: [
      'Native Android apps and Jetpack Compose UI.',
      'Server-side JVM services.',
      'Kotlin Multiplatform shared modules.',
    ],
    advantages: [
      'Far less boilerplate than classic Java.',
      'Full compatibility with existing JVM ecosystems.',
      'Safer defaults reduce runtime crashes.',
    ],
  ),
];


