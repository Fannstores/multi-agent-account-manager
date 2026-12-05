import 'package:material_ui/material_ui.dart';
import 'package:multi_agent_account_manager/core/theme/app_theme.dart';
import 'package:multi_agent_account_manager/domain/models/ai_provider.dart';
import 'package:multi_agent_account_manager/ui/core/widgets/provider_avatar.dart';
import 'package:multi_agent_account_manager/ui/features/accounts/view_models/accounts_view_model.dart';
import 'package:provider/provider.dart';

/// Layar tambah akun.
///
/// Pilih provider, beri nama akun, simpan. Login dilakukan setelahnya
/// di WebView provider — aplikasi tidak pernah meminta password Anda.
class AddAccountScreen extends StatefulWidget {
  const AddAccountScreen({super.key});

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  AiProvider _provider = AiProvider.muse;
  final _nameController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nama akun dulu.')),
      );
      return;
    }
    setState(() => _saving = true);
    final vm = context.read<AccountsViewModel>();
    await vm.addAccount(provider: _provider, displayName: name);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Akun "$name" ditambah. Ketuk akun untuk login di web.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Akun')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Pilih layanan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...AiProvider.values.map(
            (provider) {
              final selected = _provider == provider;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? AppTheme.teal : null,
                  ),
                  trailing: ProviderAvatar(provider: provider, radius: 18),
                  title: Text(provider.label),
                  subtitle: Text(provider.homeUrl),
                  selected: selected,
                  onTap: () => setState(() => _provider = provider),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Nama akun',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'Contoh: Muse — Kerja',
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 8),
          Text(
            'Login dilakukan di halaman web provider, langsung di dalam '
            'aplikasi. Aplikasi tidak pernah meminta atau menyimpan '
            'password Anda.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan Akun'),
            ),
          ),
        ],
      ),
    );
  }
}
