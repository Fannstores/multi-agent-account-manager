import 'package:multi_agent_account_manager/data/services/storage_service.dart';
import 'package:multi_agent_account_manager/domain/models/chat_message.dart';
import 'package:multi_agent_account_manager/domain/models/group_chat.dart';

/// Repository grup chat & pesan — penyimpanan lokal, tanpa server.
class GroupChatRepository {
  GroupChatRepository({required StorageService storage}) : _storage = storage;

  final StorageService _storage;

  static const String _groupsKey = 'groups_v1';
  static const String _messagesKeyPrefix = 'messages_v1_';

  List<GroupChat> _groups = <GroupChat>[];
  final Map<String, List<ChatMessage>> _messagesByGroup =
      <String, List<ChatMessage>>{};
  bool _loaded = false;

  List<GroupChat> get groups => List<GroupChat>.unmodifiable(_groups);

  List<ChatMessage> messagesOf(String groupId) {
    return List<ChatMessage>.unmodifiable(
      _messagesByGroup[groupId] ?? const <ChatMessage>[],
    );
  }

  Future<void> load() async {
    final rawGroups = await _storage.readJsonList(_groupsKey);
    _groups = rawGroups.map(GroupChat.fromJson).toList();
    _loaded = true;
  }

  Future<void> loadMessages(String groupId) async {
    final raw = await _storage.readJsonList(_messagesKeyPrefix + groupId);
    _messagesByGroup[groupId] = raw.map(ChatMessage.fromJson).toList();
  }

  Future<void> _saveGroups() async {
    await _storage.writeJsonList(
      _groupsKey,
      _groups.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> _saveMessages(String groupId) async {
    final messages = _messagesByGroup[groupId] ?? const <ChatMessage>[];
    await _storage.writeJsonList(
      _messagesKeyPrefix + groupId,
      messages.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> _ensureLoaded() async {
    if (!_loaded) await load();
  }

  Future<GroupChat> addGroup(GroupChat group) async {
    await _ensureLoaded();
    _groups = [..._groups, group];
    await _saveGroups();
    return group;
  }

  Future<void> updateGroup(GroupChat group) async {
    await _ensureLoaded();
    _groups = _groups
        .map((e) => e.id == group.id ? group : e)
        .toList();
    await _saveGroups();
  }

  Future<void> removeGroup(String groupId) async {
    await _ensureLoaded();
    _groups = _groups.where((e) => e.id != groupId).toList();
    await _saveGroups();
    _messagesByGroup.remove(groupId);
    await _storage.remove(_messagesKeyPrefix + groupId);
  }

  Future<ChatMessage> addMessage(ChatMessage message) async {
    final list = _messagesByGroup[message.groupId] ?? <ChatMessage>[];
    _messagesByGroup[message.groupId] = [...list, message];
    await _saveMessages(message.groupId);
    return message;
  }
}
