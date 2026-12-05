import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multi_agent_account_manager/core/constants/app_constants.dart';
import 'package:multi_agent_account_manager/core/theme/app_theme.dart';
import 'package:multi_agent_account_manager/domain/models/chat_message.dart';
import 'package:multi_agent_account_manager/domain/models/group_chat.dart';
import 'package:multi_agent_account_manager/ui/features/group_chat/view_models/group_chat_view_model.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

/// Layar group chat.
///
/// Satu pesan Boss dikirim ke semua anggota grup, lalu anggota menjawab
/// sesuai mode grup (paralel / review / A2A relay). Balasan anggota
/// pada v0.1 adalah simulasi lokal dan diberi label jelas.
///
/// Bisa kirim file, foto, dan video ke grup (disimpan lokal di perangkat,
/// tanpa server).
class GroupChatScreen extends StatefulWidget {
  const GroupChatScreen({super.key, required this.group});

  final GroupChat group;

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _uuid = const Uuid();
  bool _sending = false;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send({List<ChatAttachment> attachments = const []}) async {
    final text = _textController.text;
    if (text.trim().isEmpty && attachments.isEmpty) return;
    setState(() => _sending = true);
    _textController.clear();
    await context.read<GroupChatViewModel>().sendMessage(
      text,
      attachments: attachments,
    );
    if (mounted) setState(() => _sending = false);
    _scrollToBottom();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;
    final attachments = result.files
        .where((f) => f.path != null)
        .map(
          (f) => ChatAttachment(
            id: _uuid.v4(),
            kind: AttachmentKind.file,
            name: f.name,
            path: f.path!,
            sizeBytes: f.size,
          ),
        )
        .toList();
    await _send(attachments: attachments);
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    final picker = ImagePicker();
    final picked = fromCamera
        ? await picker.pickImage(source: ImageSource.camera)
        : await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    await _send(
      attachments: [
        ChatAttachment(
          id: _uuid.v4(),
          kind: AttachmentKind.photo,
          name: picked.name,
          path: picked.path,
        ),
      ],
    );
  }

  Future<void> _pickVideo() async {
    final picked = await ImagePicker().pickVideo(
      source: ImageSource.gallery,
    );
    if (picked == null) return;
    await _send(
      attachments: [
        ChatAttachment(
          id: _uuid.v4(),
          kind: AttachmentKind.video,
          name: picked.name,
          path: picked.path,
        ),
      ],
    );
  }

  void _showAttachSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.attach_file),
              title: const Text('File'),
              onTap: () {
                Navigator.of(context).pop();
                _pickFile();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Foto dari kamera'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(fromCamera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Foto dari galeri'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(fromCamera: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Video dari galeri'),
              onTap: () {
                Navigator.of(context).pop();
                _pickVideo();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupChatViewModel>();
    final group = vm.group ?? widget.group;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(group.name),
            Text(
              '${group.memberAccountIds.length} anggota · ${group.mode.label}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          PopupMenuButton<GroupChatMode>(
            icon: const Icon(Icons.tune),
            onSelected: vm.changeMode,
            itemBuilder: (context) => GroupChatMode.values
                .map(
                  (mode) => PopupMenuItem(
                    value: mode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mode.label),
                        Text(
                          mode.description,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.warningSoft,
            child: const Text(
              'Balasan anggota masih ${AppConstants.simulationLabel} — '
              'bukan jawaban nyata dari akun web. Tahap berikut: mode web.',
              style: TextStyle(color: AppTheme.warning, fontSize: 12),
            ),
          ),
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.messages.isEmpty
                ? const _EmptyChat()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: vm.messages.length,
                    itemBuilder: (context, index) {
                      return _MessageBubble(
                        message: vm.messages[index],
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file),
                    onPressed: _showAttachSheet,
                    tooltip: 'Kirim file / foto / video',
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      decoration: const InputDecoration(
                        hintText: 'Tulis pesan untuk grup…',
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send),
                    onPressed: _sending ? null : () => _send(),
                    tooltip: 'Kirim',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Belum ada pesan. Tulis pesan pertama untuk grup — semua '
          'anggota akan menjawab sesuai mode grup.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppTheme.teal : AppTheme.white,
          borderRadius: BorderRadius.circular(16),
          border: isUser
              ? null
              : Border.all(color: AppTheme.slate200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.senderLabel,
              style: TextStyle(
                color: isUser ? Colors.white70 : AppTheme.tealDark,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (message.text.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                message.text,
                style: TextStyle(
                  color: isUser ? Colors.white : AppTheme.slate900,
                  fontSize: 14,
                ),
              ),
            ],
            for (final attachment in message.attachments) ...[
              const SizedBox(height: 6),
              _AttachmentChip(attachment: attachment),
            ],
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.sentAt),
                  style: TextStyle(
                    color: isUser ? Colors.white70 : AppTheme.slate500,
                    fontSize: 11,
                  ),
                ),
                if (message.isLocalSimulation) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.warningSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      AppConstants.simulationLabel,
                      style: TextStyle(
                        color: AppTheme.warning,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({required this.attachment});

  final ChatAttachment attachment;

  @override
  Widget build(BuildContext context) {
    final icon = switch (attachment.kind) {
      AttachmentKind.photo => Icons.photo,
      AttachmentKind.video => Icons.videocam,
      AttachmentKind.file => Icons.attach_file,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.slate100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.slate700),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              attachment.name,
              style: const TextStyle(
                color: AppTheme.slate700,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
