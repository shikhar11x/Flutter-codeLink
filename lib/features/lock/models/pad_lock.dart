/// Pad ka lock state. Expiry server ke "remainingMs" se nikalte hain,
/// taaki user ki phone ki clock galat ho toh bhi sahi chale.
class PadLock {
  final String? byId;
  final String byName;
  final DateTime? until;

  const PadLock({this.byId, this.byName = '', this.until});

  static const none = PadLock();

  bool get active => until != null && until!.isAfter(DateTime.now());

  bool isMine(String? myId) => active && myId != null && byId == myId;

  /// Lock hai aur mere dwara nahi lagaya gaya.
  bool blocks(String? myId) => active && !isMine(myId);

  Duration get remaining {
    if (until == null) return Duration.zero;
    final d = until!.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  String get remainingLabel {
    final mins = (remaining.inSeconds / 60).ceil();
    if (mins < 1) return 'less than a minute';
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h == 0) return '${m}m';
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  factory PadLock.fromJson(Map<String, dynamic>? d) {
    if (d == null || d['locked'] != true) return none;
    final ms = (d['remainingMs'] as num?)?.toInt() ?? 0;
    if (ms <= 0) return none;
    return PadLock(
      byId: d['lockedById']?.toString(),
      byName: (d['lockedBy'] ?? 'Someone').toString(),
      until: DateTime.now().add(Duration(milliseconds: ms)),
    );
  }
}