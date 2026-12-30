import 'dart:async';
import 'package:flutter/material.dart';
import '../models/pad_lock.dart';

/// "2h 14m left" — apne aap refresh hota rehta hai.
class LockCountdown extends StatefulWidget {
  final PadLock lock;
  final TextStyle? style;

  const LockCountdown({super.key, required this.lock, this.style});

  @override
  State<LockCountdown> createState() => _LockCountdownState();
}

class _LockCountdownState extends State<LockCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '${widget.lock.remainingLabel} left',
      maxLines: 1,
      style: widget.style,
    );
  }
}