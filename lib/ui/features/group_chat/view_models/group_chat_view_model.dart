import 'package:flutter/foundation.dart';
import 'package:multi_agent_account_manager/data/repositories/group_chat_repository.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';
import 'package:multi_agent_account_manager/domain/models/chat_message.dart';
import 'package:multi_agent_account_manager/domain/models/group_chat.dart';
import 'package:multi_agent_account_manager/domain/use_cases/relay_engine.dart';
import 'package:uuid/uuid.dart';

/// ViewModel group chat (MVVM).
///
/// Pesan pengguna masuk, lalu [RelayEngine] menghasilkan balasan anggota
/// sesuai mode grup (paralel / review / A2A relay). Semua balasan
/// anggota pada v0.1 adalah simulasi lokal — lihat [RelayEngine].
class GroupChatViewModel extends ChangeNotifier {
  GroupChatViewModel({
    required GroupChatRepository repository,
    RelayEngine? relayEngine,
    Uuid? uuid,
  }) : _repository = repository,
       _relayEngine = relayEngine ?? RelayEngine(),
       _uuid = uuid ?? const Uuid();

  final GroupChatRepository _repository;
  final RelayEngine _relayEngine;
  final Uuid _uuid;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  /// Grup yang sedang dibuka.
  GroupChat? _group;
  GroupChat? get group => _group;

  /// Anggota grup (akun) yang dipilih saat ini.
  List<Account> _members = <Account>[];
  List<Account> get members => List<Account>.unmodifiable(_members);

  List<ChatMessage> get messages {
    if (_group == null) return const <ChatMessage>[];
    return _repository.messagesOf(_group!.id);
  }

  /// Semua grup yang sudah dibuat.
  List<GroupChat> get groups => _repository.groups;

  /// Muat daftar grup dari penyimpanan lokal.
  Future<void> loadGroups() async {
    _isLoading = true;
    notifyListeners();
    await _repository.load();
    _isLoading = false;
    notifyListeners();
  }

  /// Buka grup: muat pesan-pesannya.
  Future<void> openGroup(GroupChat group, List<Account> members) async {
    _isLoading = true;
    _group = group;
    _members = members;
    notifyListeners();
    await _repository.loadMessages(group.id);
    _isLoading = false;
    notifyListeners();
  }

  /// Buat grup baru.
  Future<GroupChat> createGroup({
    required String name,
    required List<String> memberAccountIds,
    GroupChatMode mode = GroupChatMode.parallel,
  }) async {
    final group = GroupChat(
      id: _uuid.v4(),
      name: name.trim(),
      memberAccountIds: memberAccountIds,
      mode: mode,
      createdAt: DateTime.now(),
    );
    await _repository.addGroup(group);
    notifyListeners();
    return group;
  }

  /// Ganti mode kerja grup.
  Future<void> changeMode(GroupChatMode mode) async {
    final group = _group;
    if (group == null) return;
    _group = group.copyWith(mode: mode);
    await _repository.updateGroup(_group!);
    notifyListeners();
  }

  /// Kirim pesan pengguna + lampiran, lalu jalankan balasan anggota.
  Future<void> sendMessage(
    String text, {
    List<ChatAttachment> attachments = const <ChatAttachment>[],
  }) async {
    final group = _group;
    final trimmed = text.trim();
    if (group == null) return;
    if (trimmed.isEmpty && attachments.isEmpty) return;

    final userMessage = ChatMessage(
      id: _uuid.v4(),
      groupId: group.id,
      senderLabel: 'Boss',
      text: trimmed,
      sentAt: DateTime.now(),
      attachments: attachments,
    );
    await _repository.addMessage(userMessage);
    notifyListeners();

    final replies = _relayEngine.respond(
      group: group,
      members: _members,
      userText: trimmed,
    );
    for (final reply in replies) {
      await _repository.addMessage(reply);
    }
    notifyListeners();
  }
}
