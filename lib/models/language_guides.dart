//lesson informations

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LanguageGuide {
  final String key;
  final String name;
  final String heading;
  final String intro;
  final List<String> features;
  final List<String> uses;
  final String sampleCode;
  final String sampleOutput;
  final List<String> advantages;
  final String conclusion;
  final String learnUrl;

  const LanguageGuide({
    required this.key,
    required this.name,
    required this.heading,
    required this.intro,
    required this.features,
    required this.uses,
    required this.sampleCode,
    required this.sampleOutput,
    required this.advantages,
    required this.conclusion,
    required this.learnUrl,
  });
}

const List<LanguageGuide> kLanguageGuides = [
  LanguageGuide(
    key: 'java',
    name: 'Java',
    heading: 'A Brief Introduction to Java',
    intro:
    'Java is a high-level, object-oriented programming language developed by Sun Microsystems in 1995. It is widely used to develop desktop applications, mobile applications, web applications, and enterprise software.',
    features: [
      'Platform Independent: Runs on different operating systems via the JVM.',
      'Object-Oriented: Organizes code with classes and objects.',
      'Secure: Built-in bytecode verification and runtime security.',
      'Robust: Strong type checking and exception handling.',
      'Multithreaded: Supports concurrent execution.',
    ],
    uses: [
      'Android application development.',
      'Enterprise backend systems.',
      'Web applications and APIs.',
      'Desktop tools.',
    ],
    sampleCode: '''public class Main {
    public static void main(String[] args) {
        System.out.println("Hello, World!");
    }
}''',
    sampleOutput: 'Hello, World!',
    advantages: [
      'Mature ecosystem and tooling.',
      'Strong backward compatibility.',
      'Large community and documentation.',
    ],
    conclusion:
    'Java is a reliable choice for structured OOP, backend services, and Android fundamentals.',
    learnUrl: 'https://dev.java/learn/',
  ),
  LanguageGuide(
    key: 'python',
    name: 'Python',
    heading: 'A Brief Introduction to Python',
    intro:
    'Python is a high-level, interpreted programming language known for clean syntax and rapid development across scripting, backend APIs, automation, and data work.',
    features: [
      'Readable syntax using indentation.',
      'Dynamic typing and automatic memory management.',
      'Huge standard library and third-party ecosystem.',
      'Supports procedural, OOP, and functional styles.',
    ],
    uses: [
      'Data analysis and machine learning.',
      'Web backends and automation scripts.',
      'Prototyping and coursework.',
    ],
    sampleCode: '''def main():
    print("Hello, World!")

if __name__ == "__main__":
    main()''',
    sampleOutput: 'Hello, World!',
    advantages: [
      'Fast to write and read.',
      'Strong community support.',
      'Easy integration with C/C++ libraries.',
    ],
    conclusion:
    'Python is ideal when clarity, speed of iteration, and data/automation libraries matter most.',
    learnUrl: 'https://docs.python.org/3/tutorial/',
  ),
  LanguageGuide(
    key: 'javascript',
    name: 'JavaScript',
    heading: 'A Brief Introduction to JavaScript',
    intro:
    'JavaScript is the core programming language of the web, running in browsers for interactive UIs and on servers via runtimes like Node.js.',
    features: [
      'Event-driven and asynchronous (Promises, async/await).',
      'Runs natively in every modern browser.',
      'First-class functions and flexible object model.',
    ],
    uses: [
      'Frontend web apps and SPAs.',
      'Full-stack APIs and tooling.',
      'Cross-platform desktop/mobile shells.',
    ],
    sampleCode: '''function greet() {
  console.log("Hello, World!");
}

greet();''',
    sampleOutput: 'Hello, World!',
    advantages: [
      'Ubiquitous across web clients.',
      'Instant feedback in dev tools.',
      'Massive package ecosystem.',
    ],
    conclusion:
    'JavaScript is essential for interactive web interfaces and full-stack JS workflows.',
    learnUrl: 'https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide',
  ),
  LanguageGuide(
    key: 'cpp',
    name: 'C++',
    heading: 'A Brief Introduction to C++',
    intro:
    'C++ is a compiled systems programming language extending C with object-oriented and generic programming for high-performance software.',
    features: [
      'Deterministic performance and low-level memory control.',
      'Templates and RAII resource management.',
      'Rich Standard Template Library (STL).',
    ],
    uses: [
      'Game engines and graphics.',
      'Embedded systems and drivers.',
      'High-frequency trading and compilers.',
    ],
    sampleCode: '''#include <iostream>

int main() {
    std::cout << "Hello, World!\\n";
    return 0;
}''',
    sampleOutput: 'Hello, World!',
    advantages: [
      'Fine-grained control over CPU and memory.',
      'Zero-overhead abstractions when used carefully.',
    ],
    conclusion:
    'C++ fits latency-critical systems where hardware control is non-negotiable.',
    learnUrl: 'https://cplusplus.com/doc/tutorial/',
  ),
  LanguageGuide(
    key: 'dart',
    name: 'Dart',
    heading: 'A Brief Introduction to Dart',
    intro:
    'Dart is a client-optimized language developed for fast UI rendering and cross-platform apps, best known as the language behind Flutter.',
    features: [
      'Sound null safety by default.',
      'JIT compilation for stateful hot reload and AOT for native builds.',
      'Async/await and isolates for concurrency.',
    ],
    uses: [
      'Flutter Android and iOS apps.',
      'Command-line tools and scripts.',
    ],
    sampleCode: '''void main() {
  print('Hello, World!');
}''',
    sampleOutput: 'Hello, World!',
    advantages: [
      'Tight integration with Flutter widgets.',
      'Predictable tooling and formatting.',
    ],
    conclusion:
    'Dart streamlines building responsive mobile UIs from a single codebase.',
    learnUrl: 'https://dart.dev/language',
  ),
  LanguageGuide(
    key: 'sql',
    name: 'SQL',
    heading: 'A Brief Introduction to SQL',
    intro:
    'SQL (Structured Query Language) is the standard declarative language for defining, querying, and updating relational database tables.',
    features: [
      'Declarative queries (SELECT, JOIN, GROUP BY).',
      'ACID transactions and relational constraints.',
      'Used across SQLite, PostgreSQL, MySQL, and more.',
    ],
    uses: [
      'Local mobile storage (such as sqflite).',
      'Transactional backends and reporting.',
    ],
    sampleCode: '''SELECT 'Hello, World!' AS greeting;''',
    sampleOutput: 'greeting: Hello, World!',
    advantages: [
      'Portable concepts across relational engines.',
      'Efficient set-based filtering and aggregation.',
    ],
    conclusion:
    'SQL is foundational for persisting and querying structured application data.',
    learnUrl: 'https://www.sqlite.org/lang.html',
  ),
];

LanguageGuide guideForLanguage(String language) {
  final normalized = language.trim().toLowerCase();
  if (normalized == 'c++' || normalized == 'cpp') {
    return kLanguageGuides.firstWhere((g) => g.key == 'cpp');
  }
  if (normalized == 'js' || normalized == 'javascript') {
    return kLanguageGuides.firstWhere((g) => g.key == 'javascript');
  }
  if (normalized == 'py' || normalized == 'python') {
    return kLanguageGuides.firstWhere((g) => g.key == 'python');
  }
  for (final g in kLanguageGuides) {
    if (g.key == normalized || g.name.toLowerCase() == normalized) {
      return g;
    }
  }
  return kLanguageGuides.first;
}

Future<void> openLearnUrl(BuildContext context, String rawUrl) async {
  final uri = Uri.parse(rawUrl);
  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not open $rawUrl')),
    );
  }
}

