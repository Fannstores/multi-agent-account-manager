import 'package:material_ui/material_ui.dart';
import 'package:multi_agent_account_manager/core/constants/app_constants.dart';
import 'package:multi_agent_account_manager/ui/features/accounts/view_models/accounts_view_model.dart';
import 'package:multi_agent_account_manager/ui/features/accounts/views/accounts_screen.dart';
import 'package:multi_agent_account_manager/ui/features/group_chat/view_models/group_chat_view_model.dart';
import 'package:multi_agent_account_manager/ui/features/group_chat/views/group_list_screen.dart';
import 'package:multi_agent_account_manager/ui/features/settings/views/settings_screen.dart';
import 'package:provider/provider.dart';

/// Layar utama: navigasi bawah 3 tab — Akun, Grup, Pengaturan.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const List<Widget> _pages = <Widget>[
    AccountsScreen(),
    GroupListScreen(),
    SettingsScreen(),
  ];

  static const List<String> _titles = <String>[
    'Akun',
    'Grup Chat',
    'Pengaturan',
  ];

  @override
  void initState() {
    super.initState();
    // Muat data awal sekali saat aplikasi dibuka.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AccountsViewModel>().load();
      context.read<GroupChatViewModel>().loadGroups();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? AppConstants.appName : _titles[_index]),
        actions: _index == 0
            ? [
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Tambah Akun',
                  onPressed: () {
                    Navigator.of(context).pushNamed('/add-account');
                  },
                ),
              ]
            : null,
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (index) => setState(() => _index = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.manage_accounts),
            label: 'Akun',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.forum),
            label: 'Grup',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
