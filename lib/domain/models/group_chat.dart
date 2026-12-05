/// Mode kerja group chat — sama seperti cara kerja tim developer kita.
///
/// - [parallel]: semua anggota menjawab bersamaan (diskusi paralel).
/// - [review]: semua anggota menjawab, lalu satu anggota merangkum /
///   mereview hasil diskusi.
/// - [relay]: anggota menjawab berurutan, satu demi satu (A2A relay).
enum GroupChatMode {
  parallel('Paralel', 'Semua anggota menjawab bersamaan'),
  review('Review', 'Semua menjawab, lalu satu anggota mereview'),
  relay('A2A Relay', 'Anggota menjawab berurutan, satu demi satu');

  const GroupChatMode(this.label, this.description);

  final String label;
  final String description;
}

/// Satu grup chat antar akun.
class GroupChat {
  const GroupChat({
    required this.id,
    required this.name,
    required this.memberAccountIds,
    this.mode = GroupChatMode.parallel,
    this.createdAt,
  });

  final String id;

  /// Nama grup, mis. "Tim Riset".
  final String name;

  /// ID akun anggota grup.
  final List<String> memberAccountIds;

  /// Mode kerja grup ini.
  final GroupChatMode mode;

  final DateTime? createdAt;

  GroupChat copyWith({
    String? id,
    String? name,
    List<String>? memberAccountIds,
    GroupChatMode? mode,
    DateTime? createdAt,
  }) {
    return GroupChat(
      id: id ?? this.id,
      name: name ?? this.name,
      memberAccountIds: memberAccountIds ?? this.memberAccountIds,
      mode: mode ?? this.mode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'memberAccountIds': memberAccountIds,
    'mode': mode.name,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory GroupChat.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'] as String? ?? GroupChatMode.parallel.name;
    return GroupChat(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      memberAccountIds:
          (json['memberAccountIds'] as List<dynamic>? ?? [])
              .whereType<String>()
              .toList(),
      mode: GroupChatMode.values.firstWhere(
        (e) => e.name == modeName,
        orElse: () => GroupChatMode.parallel,
      ),
      createdAt: json['createdAt'] is String
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
