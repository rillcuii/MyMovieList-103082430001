// Hosts the three main tabs and preserves their state while switching.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'beranda_page.dart';
import 'profil_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final RxInt _selectedIndex = 0.obs;

  static const _pages = [BerandaPage(), _DaftarFilmTab(), ProfilPage()];

  @override
  void dispose() {
    _selectedIndex.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedIndex = _selectedIndex.value;

      return Scaffold(
        body: IndexedStack(index: selectedIndex, children: _pages),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) => _selectedIndex.value = index,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.movie_outlined),
              activeIcon: Icon(Icons.movie),
              label: 'Daftar Film',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      );
    });
  }
}

class _DaftarFilmTab extends StatelessWidget {
  const _DaftarFilmTab();

  @override
  Widget build(BuildContext context) {
    return const SafeArea(child: Center(child: Text('Daftar Film')));
  }
}
