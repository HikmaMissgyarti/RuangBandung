import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/agenda.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav.dart';
import 'daftar_page.dart';
import 'form_page.dart';
import 'home_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tab = 0;
  String? filter;
  List<Agenda> data = [];

  @override
  void initState() {
    super.initState();
    muat();
    DatabaseHelper.berubah.addListener(muat);
  }

  @override
  void dispose() {
    DatabaseHelper.berubah.removeListener(muat);
    super.dispose();
  }

  Future<void> muat() async {
    final d = await DatabaseHelper.semua();
    if (mounted) setState(() => data = d);
  }

  Future<void> tambah() async {
    final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const FormPage()));
    if (ok == true && mounted) setState(() => tab = 1);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: IndexedStack(index: tab, children: [
            HomePage(data: data, onKategori: (k) => setState(() { filter = k; tab = 1; })),
            DaftarPage(data: data, filter: filter, onKategori: (k) => setState(() => filter = filter == k ? null : k)),
          ]),
        ),
        floatingActionButton: FloatingActionButton.large(
          tooltip: 'Tambah Agenda',
          backgroundColor: bata,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          elevation: 6,
          onPressed: tambah,
          child: const Icon(Icons.add_rounded, size: 40),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomNav(tab: tab, onTab: (i) => setState(() => tab = i)),
      );
}
