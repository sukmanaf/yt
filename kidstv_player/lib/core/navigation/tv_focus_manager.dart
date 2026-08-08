import 'package:flutter/services.dart';

/// Mengelola navigasi D-pad untuk grid layout di Android TV.
///
/// Cara pakai:
/// ```dart
/// final manager = TVFocusManager(columns: 4, itemCount: 8);
/// manager.onKeyEvent(event, currentIndex, onMoveTo: (newIndex) { ... });
/// ```
class TVFocusManager {
  /// Jumlah kolom dalam grid
  final int columns;

  /// Jumlah total item
  final int itemCount;

  /// Apakah navigasi wrap-around (kanan paling → kiri paling)
  final bool wrapAround;

  const TVFocusManager({
    required this.columns,
    required this.itemCount,
    this.wrapAround = false,
  });

  /// Total baris dalam grid
  int get rows => (itemCount / columns).ceil();

  // ── Kalkulasi Index ───────────────────────────────────────────────────────────

  /// Index item di kanan (null jika tidak ada)
  int? rightOf(int index) {
    final col = index % columns;
    if (col == columns - 1) {
      // Sudah di kolom paling kanan
      return wrapAround ? (index - col) : null; // wrap ke kiri baris sama
    }
    final next = index + 1;
    return next < itemCount ? next : null;
  }

  /// Index item di kiri (null jika tidak ada)
  int? leftOf(int index) {
    final col = index % columns;
    if (col == 0) {
      // Sudah di kolom paling kiri
      if (wrapAround) {
        final lastInRow = index + columns - 1;
        return lastInRow < itemCount ? lastInRow : itemCount - 1;
      }
      return null;
    }
    return index - 1;
  }

  /// Index item di bawah (null jika tidak ada)
  int? belowOf(int index) {
    final next = index + columns;
    return next < itemCount ? next : null;
  }

  /// Index item di atas (null jika tidak ada)
  int? aboveOf(int index) {
    final prev = index - columns;
    return prev >= 0 ? prev : null;
  }

  // ── Key Event Handler ─────────────────────────────────────────────────────────

  /// Handle KeyEvent D-pad dan panggil callback dengan index baru.
  ///
  /// Returns: `true` jika event dihandle (navigasi berhasil), `false` jika tidak.
  bool handleKeyEvent(
    KeyEvent event,
    int currentIndex, {
    required void Function(int newIndex) onMoveTo,
    VoidCallback? onEnter,
    VoidCallback? onBack,
  }) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return false;
    }

    final key = event.logicalKey;

    // D-pad navigasi
    if (key == LogicalKeyboardKey.arrowRight) {
      final next = rightOf(currentIndex);
      if (next != null) {
        onMoveTo(next);
        return true;
      }
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      final prev = leftOf(currentIndex);
      if (prev != null) {
        onMoveTo(prev);
        return true;
      }
    } else if (key == LogicalKeyboardKey.arrowDown) {
      final below = belowOf(currentIndex);
      if (below != null) {
        onMoveTo(below);
        return true;
      }
    } else if (key == LogicalKeyboardKey.arrowUp) {
      final above = aboveOf(currentIndex);
      if (above != null) {
        onMoveTo(above);
        return true;
      }
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.space) {
      onEnter?.call();
      return true;
    } else if (key == LogicalKeyboardKey.escape ||
        key == LogicalKeyboardKey.goBack) {
      onBack?.call();
      return true;
    }

    return false;
  }

  // ── Row Navigation (untuk list vertikal) ─────────────────────────────────────

  /// Buat TVFocusManager untuk list (1 kolom)
  static TVFocusManager list({required int itemCount}) {
    return TVFocusManager(columns: 1, itemCount: itemCount);
  }

  /// Buat TVFocusManager untuk home grid (4 kolom)
  static TVFocusManager homeGrid({required int itemCount}) {
    return TVFocusManager(columns: 4, itemCount: itemCount);
  }

  /// Buat TVFocusManager untuk category grid (2 kolom)
  static TVFocusManager categoryGrid({required int itemCount}) {
    return TVFocusManager(columns: 2, itemCount: itemCount);
  }
}
