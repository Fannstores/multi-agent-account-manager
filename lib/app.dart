import 'package:material_ui/material_ui.dart';
import 'package:multi_agent_account_manager/core/theme/app_theme.dart';
import 'package:multi_agent_account_manager/data/repositories/account_repository.dart';
import 'package:multi_agent_account_manager/data/repositories/group_chat_repository.dart';
import 'package:multi_agent_account_manager/data/services/storage_service.dart';
import 'package:multi_agent_account_manager/ui/features/accounts/view_models/accounts_view_model.dart';
import 'package:multi_agent_account_manager/ui/features/accounts/views/add_account_screen.dart';
import 'package:multi_agent_account_manager/ui/features/group_chat/view_models/group_chat_view_model.dart';
import 'package:multi_agent_account_manager/ui/features/home/home_screen.dart';
import 'package:provider/provider.dart';

/// Root widget aplikasi.
///
/// Dependency injection sederhana (tanpa service locator global):
/// StorageService → Repository → ViewModel, disuntik lewat Provider.
/// Urutan: service dibuat dulu, repository memakai service, view model
/// memakai repository.
class MaamApp extends StatelessWidget {
  const MaamApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final accountRepository = AccountRepository(storage: storage);
    final groupChatRepository = GroupChatRepository(storage: storage);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AccountsViewModel>(
          create: (_) =>
              AccountsViewModel(accountRepository: accountRepository),
        ),
        ChangeNotifierProvider<GroupChatViewModel>(
          create: (_) =>
              GroupChatViewModel(repository: groupChatRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Manajer Akun Multi-Agent',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: const HomeScreen(),
        routes: {
          '/add-account': (_) => const AddAccountScreen(),
        },
      ),
    );
  }
}
