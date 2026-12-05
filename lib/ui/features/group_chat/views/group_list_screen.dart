import 'package:material_ui/material_ui.dart';
import 'package:multi_agent_account_manager/core/theme/app_theme.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';
import 'package:multi_agent_account_manager/domain/models/group_chat.dart';
import 'package:multi_agent_account_manager/ui/features/accounts/view_models/accounts_view_model.dart';
import 'package:multi_agent_account_manager/ui/features/group_chat/view_models/group_chat_view_model.dart';
import 'package:multi_agent_account_manager/ui/features/group_chat/views/group_chat_screen.dart';
import 'package:provider/provider.dart';

/// Layar daftar group chat.
///
/// Menampilkan semua grup, dan tombol buat grup baru (pilih nama,
/// anggota, dan mode kerja).
class GroupListScreen extends StatelessWidget {
  const GroupListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupChatViewModel>();
    final accountsVm = context.watch<AccountsViewModel>();

    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.groups.isEmpty) {
      return _EmptyGroups(
        onCreate: () => _showCreateGroup(context, accountsVm.accounts),
      );
    }
    return Stack(
      children: [
        ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: vm.groups.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final group = vm.groups[index];
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.group)),
                title: Text(group.name),
                subtitle: Text(
                  '${group.memberAccountIds.length} anggota · '
                  '${group.mode.label}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final members = accountsVm.accounts
                      .where(
                        (a) => group.memberAccountIds.contains(a.id),
                      )
                      .toList();
                  await vm.openGroup(group, members);
                  if (!context.mounted) return;
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GroupChatScreen(group: group),
                    ),
                  );
                },
              ),
            );
          },
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: () =>
                _showCreateGroup(context, accountsVm.accounts),
            icon: const Icon(Icons.add),
            label: const Text('Buat Grup'),
          ),
        ),
      ],
    );
  }

  Future<void> _showCreateGroup(
    BuildContext context,
    List<Account> accounts,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _CreateGroupDialog(accounts: accounts),
    );
  }
}

class _EmptyGroups extends StatelessWidget {
  const _EmptyGroups({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.forum, size: 56, color: Colors.teal),
            const SizedBox(height: 16),
            Text(
              'Belum ada grup',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Buat grup untuk mendiskusikan satu hal dengan beberapa '
              'akun sekaligus — paralel, review, atau A2A relay.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Buat Grup'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateGroupDialog extends StatefulWidget {
  const _CreateGroupDialog({required this.accounts});

  final List<Account> accounts;

  @override
  State<_CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<_CreateGroupDialog> {
  final _nameController = TextEditingController();
  final _selectedIds = <String>{};
  GroupChatMode _mode = GroupChatMode.parallel;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi nama grup dan pilih minimal 1 anggota.'),
        ),
      );
      return;
    }
    final vm = context.read<GroupChatViewModel>();
    final group = await vm.createGroup(
      name: name,
      memberAccountIds: _selectedIds.toList(),
      mode: _mode,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    final accountsVm = context.read<AccountsViewModel>();
    final members = accountsVm.accounts
        .where((a) => group.memberAccountIds.contains(a.id))
        .toList();
    await vm.openGroup(group, members);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GroupChatScreen(group: group),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabledAccounts = widget.accounts
        .where((a) => a.isEnabled)
        .toList();
    return AlertDialog(
      title: const Text('Buat Grup'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Nama grup, contoh: Tim Riset',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Mode kerja',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...GroupChatMode.values.map(
              (mode) {
                final selected = _mode == mode;
                return ListTile(
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? AppTheme.teal : null,
                  ),
                  title: Text(mode.label),
                  subtitle: Text(mode.description),
                  contentPadding: EdgeInsets.zero,
                  selected: selected,
                  onTap: () => setState(() => _mode = mode),
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Anggota',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (enabledAccounts.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Tambah akun dulu di tab Akun.'),
              ),
            ...enabledAccounts.map(
              (account) => CheckboxListTile(
                value: _selectedIds.contains(account.id),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _selectedIds.add(account.id);
                    } else {
                      _selectedIds.remove(account.id);
                    }
                  });
                },
                title: Text(account.displayName),
                subtitle: Text(account.provider.label),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Buat')),
      ],
    );
  }
}
