import 'package:multi_agent_account_manager/data/services/agent_simulator.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';
import 'package:multi_agent_account_manager/domain/models/chat_message.dart';
import 'package:multi_agent_account_manager/domain/models/group_chat.dart';
import 'package:uuid/uuid.dart';

/// Mesin orkestrasi group chat — cara kerja tim developer kita.
///
/// Mengubah satu pesan pengguna menjadi urutan balasan anggota sesuai
/// mode grup:
///
/// - [GroupChatMode.parallel]: semua anggota menjawab (berurutan di daftar,
///   mewakili "bersamaan" di UI).
/// - [GroupChatMode.review]: semua anggota menjawab, lalu anggota
///   terakhir merangkum sebagai review.
/// - [GroupChatMode.relay]: anggota menjawab satu demi satu (A2A relay).
///
/// Semua balasan pada v0.1 adalah simulasi lokal — lihat
/// [AgentSimulator]. Urutan dan perannya nyata, isinya contoh.
class RelayEngine {
  RelayEngine({AgentSimulator? simulator, Uuid? uuid})
    : _simulator = simulator ?? AgentSimulator(),
      _uuid = uuid ?? const Uuid();

  final AgentSimulator _simulator;
  final Uuid _uuid;

  /// Hasilkan balasan anggota untuk [userText] di [group].
  ///
  /// [members] adalah akun anggota yang aktif (isEnabled). Urutan balasan
  /// mengikuti mode grup. Mengembalikan daftar pesan baru (belum disimpan —
  /// penyimpanan tugas repository / view model).
  List<ChatMessage> respond({
    required GroupChat group,
    required List<Account> members,
    required String userText,
  }) {
    final enabled = members
        .where((a) => a.isEnabled && group.memberAccountIds.contains(a.id))
        .toList();
    if (enabled.isEmpty) return <ChatMessage>[];

    final now = DateTime.now();
    final replies = <ChatMessage>[];

    switch (group.mode) {
      case GroupChatMode.parallel:
        for (final member in enabled) {
          replies.add(_reply(group, member, userText, now));
        }
      case GroupChatMode.review:
        for (final member in enabled) {
          replies.add(_reply(group, member, userText, now));
        }
        final reviewer = enabled.last;
        replies.add(
          ChatMessage(
            id: _uuid.v4(),
            groupId: group.id,
            senderLabel: reviewer.displayName,
            senderAccountId: reviewer.id,
            text: _simulator.reviewSummaryFor(
              reviewer,
              enabled.map((e) => e.displayName).toList(),
            ),
            sentAt: now,
            isLocalSimulation: true,
          ),
        );
      case GroupChatMode.relay:
        // A2A relay: satu menjawab, "diteruskan" ke berikutnya.
        for (var i = 0; i < enabled.length; i++) {
          final member = enabled[i];
          final prefix = i == 0
              ? ''
              : '(meneruskan dari ${enabled[i - 1].displayName}) ';
          replies.add(
            ChatMessage(
              id: _uuid.v4(),
              groupId: group.id,
              senderLabel: member.displayName,
              senderAccountId: member.id,
              text: '$prefix${_simulator.replyFor(member, userText)}',
              sentAt: now,
              isLocalSimulation: true,
            ),
          );
        }
    }

    return replies;
  }

  ChatMessage _reply(
    GroupChat group,
    Account member,
    String userText,
    DateTime now,
  ) {
    return ChatMessage(
      id: _uuid.v4(),
      groupId: group.id,
      senderLabel: member.displayName,
      senderAccountId: member.id,
      text: _simulator.replyFor(member, userText),
      sentAt: now,
      isLocalSimulation: true,
    );
  }
}
