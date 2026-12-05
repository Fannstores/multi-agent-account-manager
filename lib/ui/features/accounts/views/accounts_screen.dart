import 'package:material_ui/material_ui.dart';
import 'package:multi_agent_account_manager/core/theme/app_theme.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';
import 'package:multi_agent_account_manager/ui/core/widgets/provider_avatar.dart';
import 'package:multi_agent_account_manager/ui/core/widgets/quota_bar.dart';
import 'package:multi_agent_account_manager/ui/features/accounts/view_models/accounts_view_model.dart';
import 'package:multi_agent_account_manager/ui/features/accounts/views/add_account_screen.dart';
import 'package:multi_agent_account_manager/ui/features/browser/views/account_browser_screen.dart';
import 'package:provider/provider.dart';

/// Layar daftar akun — layar utama aplikasi.
///
/// Menampilkan semua akun, akun aktif, kuota (contoh) tiap akun, dan
/// tombol tambah akun. Ketuk akun untuk membukanya di WebView.
/// Akun bisa dinyalakan/dimatikan (akun mati tidak ikut group chat).
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AccountsViewModel>(
      builder: (context, vm, _) {
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: vm.load,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }
        if (vm.accounts.isEmpty) {
          return _EmptyAccounts(onAdd: () => _openAddAccount(context));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: vm.accounts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final account = vm.accounts[index];
            return _AccountCard(account: account);
          },
        );
      },
    );
  }

  Future<void> _openAddAccount(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AddAccountScreen(),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<AccountsViewModel>();
    final quota = vm.quotaOf(account.id);
    final dimmed = !account.isEnabled;

    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            await vm.setActive(account);
            if (!context.mounted) return;
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AccountBrowserScreen(account: account),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ProviderAvatar(provider: account.provider),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            account.displayName,
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            account.provider.label,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (account.isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.tealSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Aktif',
                          style: TextStyle(
                            color: AppTheme.tealDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'toggle') {
                          await vm.toggleEnabled(account);
                        } else if (value == 'delete') {
                          await vm.remove(account);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'toggle',
                          child: Text(
                            account.isEnabled ? 'Matikan' : 'Nyalakan',
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus akun'),
                        ),
                      ],
                    ),
                  ],
                ),
                if (quota != null) ...[
                  const SizedBox(height: 12),
                  QuotaBar(quota: quota),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyAccounts extends StatelessWidget {
  const _EmptyAccounts({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.group_add, size: 56, color: AppTheme.teal),
            const SizedBox(height: 16),
            Text(
              'Belum ada akun',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tambah akun AI pertama Anda. Login dilakukan di halaman '
              'web provider, langsung di dalam aplikasi.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Akun'),
            ),
          ],
        ),
      ),
    );
  }
}
