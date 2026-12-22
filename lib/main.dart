
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/session_viewmodel.dart';
import 'viewmodels/attendance_viewmodel.dart';

import 'views/dashboard_view.dart';
import 'viewmodels/student_viewmodel.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => StudentViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => SessionViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => AttendanceViewModel(),
        ),
      ],
      child: const PresenciaApp(),
    ),
  );
}

class PresenciaApp extends StatelessWidget {
  const PresenciaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bleuNuit = Color(0xFF142B4A);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Présencia',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: bleuNuit,
          primary: bleuNuit,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: bleuNuit,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const DashboardView(),
    );
  }
}