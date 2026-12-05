import 'package:flutter_test/flutter_test.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';
import 'package:multi_agent_account_manager/domain/models/ai_provider.dart';
import 'package:multi_agent_account_manager/domain/models/chat_message.dart';
import 'package:multi_agent_account_manager/domain/models/group_chat.dart';
import 'package:multi_agent_account_manager/domain/models/quota_info.dart';
import 'package:multi_agent_account_manager/domain/use_cases/relay_engine.dart';

void main() {
  group('RelayEngine', () {
    final members = <Account>[
      const Account(
        id: 'a1',
        provider: AiProvider.muse,
        displayName: 'Muse — Kerja',
      ),
      const Account(
        id: 'a2',
        provider: AiProvider.gemini,
        displayName: 'Gemini — Riset',
      ),
      const Account(
        id: 'a3',
        provider: AiProvider.deepSeek,
        displayName: 'DeepSeek — Teknis',
      ),
    ];

    test('mode paralel: semua anggota menjawab sekali', () {
      const group = GroupChat(
        id: 'g1',
        name: 'Tim Riset',
        memberAccountIds: ['a1', 'a2', 'a3'],
        mode: GroupChatMode.parallel,
      );
      final replies = RelayEngine().respond(
        group: group,
        members: members,
        userText: 'Bantu rencanakan fitur X',
      );
      expect(replies, hasLength(3));
      expect(
        replies.map((r) => r.senderAccountId).toSet(),
        {'a1', 'a2', 'a3'},
      );
      // Semua balasan simulasi lokal dan diberi label jujur.
      expect(replies.every((r) => r.isLocalSimulation), isTrue);
    });

    test('mode review: semua menjawab + satu review', () {
      const group = GroupChat(
        id: 'g1',
        name: 'Tim Riset',
        memberAccountIds: ['a1', 'a2'],
        mode: GroupChatMode.review,
      );
      final replies = RelayEngine().respond(
        group: group,
        members: members,
        userText: 'Review rencana ini',
      );
      expect(replies, hasLength(3));
      expect(replies.last.text, contains('review'));
    });

    test('mode relay: jawaban berurutan dengan penanda terusan', () {
      const group = GroupChat(
        id: 'g1',
        name: 'Tim Riset',
        memberAccountIds: ['a1', 'a2', 'a3'],
        mode: GroupChatMode.relay,
      );
      final replies = RelayEngine().respond(
        group: group,
        members: members,
        userText: 'Kerjakan berurutan',
      );
      expect(replies, hasLength(3));
      expect(replies[0].text, isNot(contains('meneruskan')));
      expect(replies[1].text, contains('meneruskan dari Muse — Kerja'));
      expect(replies[2].text, contains('meneruskan dari Gemini — Riset'));
    });

    test('anggota yang dimatikan tidak ikut menjawab', () {
      const group = GroupChat(
        id: 'g1',
        name: 'Tim Riset',
        memberAccountIds: ['a1', 'a2'],
        mode: GroupChatMode.parallel,
      );
      final withDisabled = [
        members[0],
        members[1].copyWith(isEnabled: false),
      ];
      final replies = RelayEngine().respond(
        group: group,
        members: withDisabled,
        userText: 'Halo',
      );
      expect(replies, hasLength(1));
      expect(replies.first.senderAccountId, 'a1');
    });

    test('tidak ada anggota aktif -> tidak ada balasan', () {
      const group = GroupChat(
        id: 'g1',
        name: 'Kosong',
        memberAccountIds: [],
        mode: GroupChatMode.parallel,
      );
      final replies = RelayEngine().respond(
        group: group,
        members: members,
        userText: 'Halo',
      );
      expect(replies, isEmpty);
    });
  });

  group('Model JSON', () {
    test('Account bolak-balik JSON tetap sama', () {
      const account = Account(
        id: 'a1',
        provider: AiProvider.claude,
        displayName: 'Claude — Pribadi',
      );
      final restored = Account.fromJson(account.toJson());
      expect(restored.id, account.id);
      expect(restored.provider, AiProvider.claude);
      expect(restored.displayName, 'Claude — Pribadi');
    });

    test('ChatMessage dengan lampiran bolak-balik JSON tetap sama', () {
      final message = ChatMessage(
        id: 'm1',
        groupId: 'g1',
        senderLabel: 'Boss',
        text: 'Lihat file ini',
        sentAt: DateTime.utc(2026, 12, 5, 10, 0),
        attachments: const [
          ChatAttachment(
            id: 'att1',
            kind: AttachmentKind.photo,
            name: 'desain.png',
            path: '/tmp/desain.png',
          ),
        ],
      );
      final restored = ChatMessage.fromJson(message.toJson());
      expect(restored.attachments, hasLength(1));
      expect(restored.attachments.first.kind, AttachmentKind.photo);
      expect(restored.attachments.first.name, 'desain.png');
    });
  });

  group('QuotaInfo', () {
    test('angka contoh selalu ditandai isSample', () {
      const quota = QuotaInfo(
        accountId: 'a1',
        used: 30,
        limit: 100,
        periodLabel: 'Hari ini',
      );
      expect(quota.isSample, isTrue);
      expect(quota.remaining, 70);
      expect(quota.usedFraction, closeTo(0.3, 0.001));
    });
  });
}
