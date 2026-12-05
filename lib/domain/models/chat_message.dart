/// Jenis lampiran yang bisa dikirim ke group chat.
enum AttachmentKind { file, photo, video }

/// Satu lampiran pada pesan group chat.
class ChatAttachment {
  const ChatAttachment({
    required this.id,
    required this.kind,
    required this.name,
    required this.path,
    this.sizeBytes,
  });

  final String id;
  final AttachmentKind kind;

  /// Nama file yang tampil di UI.
  final String name;

  /// Path lokal file di perangkat (tidak ada server — file tinggal di sini).
  final String path;

  /// Ukuran file dalam byte, kalau diketahui.
  final int? sizeBytes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'name': name,
    'path': path,
    'sizeBytes': sizeBytes,
  };

  factory ChatAttachment.fromJson(Map<String, dynamic> json) {
    final kindName = json['kind'] as String? ?? AttachmentKind.file.name;
    return ChatAttachment(
      id: json['id'] as String? ?? '',
      kind: AttachmentKind.values.firstWhere(
        (e) => e.name == kindName,
        orElse: () => AttachmentKind.file,
      ),
      name: json['name'] as String? ?? '',
      path: json['path'] as String? ?? '',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
    );
  }
}

/// Satu pesan di group chat.
///
/// Pesan bisa dari pengguna (Boss) atau dari salah satu akun anggota.
/// Pesan dari akun anggota pada mode simulasi lokal diberi label jelas
/// di UI ("Simulasi lokal") — aplikasi tidak punya server dan tidak
/// mengklaim akun web itu benar-benar yang menjawab.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.groupId,
    required this.senderLabel,
    required this.text,
    required this.sentAt,
    this.senderAccountId,
    this.attachments = const <ChatAttachment>[],
    this.isLocalSimulation = false,
  });

  final String id;

  /// ID grup pemilik pesan.
  final String groupId;

  /// Nama pengirim yang tampil, mis. "Boss" atau "Gemini — Kerja".
  final String senderLabel;

  /// ID akun pengirim, null kalau pengirimnya pengguna.
  final String? senderAccountId;

  /// Isi pesan.
  final String text;

  /// Waktu pesan dikirim.
  final DateTime sentAt;

  /// Lampiran file / foto / video.
  final List<ChatAttachment> attachments;

  /// `true` = balasan simulasi lokal (bukan jawaban nyata dari akun web).
  final bool isLocalSimulation;

  /// Pesan dari pengguna (Boss).
  bool get isFromUser => senderAccountId == null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'groupId': groupId,
    'senderLabel': senderLabel,
    'senderAccountId': senderAccountId,
    'text': text,
    'sentAt': sentAt.toIso8601String(),
    'attachments': attachments.map((e) => e.toJson()).toList(),
    'isLocalSimulation': isLocalSimulation,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String? ?? '',
      groupId: json['groupId'] as String? ?? '',
      senderLabel: json['senderLabel'] as String? ?? '',
      senderAccountId: json['senderAccountId'] as String?,
      text: json['text'] as String? ?? '',
      sentAt: DateTime.tryParse(json['sentAt'] as String? ?? '') ??
          DateTime.now(),
      attachments: (json['attachments'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ChatAttachment.fromJson)
          .toList(),
      isLocalSimulation: json['isLocalSimulation'] as bool? ?? false,
    );
  }
}
