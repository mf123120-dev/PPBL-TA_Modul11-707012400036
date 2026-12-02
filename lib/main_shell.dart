import 'package:flutter/material.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'report_repository.dart';
import 'reports_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final repo = ReportRepository();
  late Future<List<Report>> reports = repo.list();
  int index = 0;

  void refresh() => setState(() => reports = repo.list());

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(reports: reports, onRefresh: refresh),
      ReportsPage(repo: repo, reports: reports, onChanged: refresh),
      const ProfilePage(),
    ];
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Laporan'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
