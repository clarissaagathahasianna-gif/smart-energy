import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/energy_log.dart';
import '../services/auth_service.dart';
import '../services/energy_service.dart';
import '../services/error_message.dart';
import '../widgets/snackbar.dart';
import 'auth/login_screen.dart';
import 'dashboard_screen.dart';
import 'logs/log_form_screen.dart';
import 'logs/log_list_screen.dart';
import 'profile_screen.dart';

/// Kerangka utama setelah login: BottomNavigationBar dengan 3 menu.
/// Daftar catatan disimpan di sini agar Beranda dan Catatan selalu sama.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _auth = AuthService();
  final _energy = EnergyService();
  int _index = 0;
  List<EnergyLog> _logs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final logs = await _energy.fetchLogs();
      if (!mounted) return;
      setState(() => _logs = logs);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = errorMessage(e));
      // Jika data lama masih tampil, beri tahu lewat SnackBar.
      if (_logs.isNotEmpty) showSnack(context, errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([EnergyLog? log]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => LogFormScreen(initial: log)),
    );
    if (saved != true || !mounted) return;
    showSnack(context, log == null ? 'Catatan disimpan' : 'Perubahan disimpan');
    await _reload();
  }

  Future<void> _delete(EnergyLog log) async {
    try {
      await _energy.deleteLog(log.id);
      if (!mounted) return;
      setState(() => _logs = _logs.where((l) => l.id != log.id).toList());
      showSnack(context, '${log.deviceName} dihapus');
    } catch (e) {
      if (mounted) showSnack(context, errorMessage(e), error: true);
    }
  }

  Future<void> _logout() async {
    try {
      await _auth.logout();
    } catch (e) {
      if (mounted) showSnack(context, errorMessage(e), error: true);
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
    showSnackOn(messenger, 'Kamu sudah keluar');
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final pages = [
      DashboardScreen(
        logs: _logs,
        loading: _loading,
        error: _error,
        onRefresh: _reload,
        onAdd: () => _openForm(),
      ),
      LogListScreen(
        logs: _logs,
        loading: _loading,
        error: _error,
        onRefresh: _reload,
        onEdit: _openForm,
        onDelete: _delete,
      ),
      ProfileScreen(
        email: user?.email ?? '-',
        joinedAt: user == null ? null : DateTime.tryParse(user.createdAt),
        logCount: _logs.length,
        onLogout: _logout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      // Tombol tambah hanya di menu Catatan. Diletakkan di Scaffold ini agar
      // otomatis terdorong ke atas saat SnackBar muncul.
      floatingActionButton: _index == 1
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            )
          : null,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Catatan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
