import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../art/worlds/icons.dart';
import '../model/match.dart';
import '../model/rival.dart';
import 'timers.dart';

/// What a dialog shows. The view decides how.
sealed class DialogContent {
  const DialogContent();
}

class AboutContent extends DialogContent {
  const AboutContent();
}

class ConfirmContent extends DialogContent {
  const ConfirmContent({
    required this.title,
    required this.text,
    required this.yes,
    required this.glyph,
    required this.onYes,
  });
  final String title, text, yes;
  final Glyph glyph;
  final void Function() onYes;
}

class PausedContent extends DialogContent {
  const PausedContent({required this.onRestart, required this.onMenu});
  final void Function() onRestart, onMenu;
}

class ResultContent extends DialogContent {
  const ResultContent({
    required this.result,
    required this.onRematch,
    required this.onHarder,
  });
  final RoundResult result;
  final void Function() onRematch;
  final void Function(Difficulty) onHarder;
}

class DialogEntry {
  const DialogEntry(
    this.id,
    this.content, {
    this.onClose,
    this.closing = false,
  });
  final int id;
  final DialogContent content;
  final void Function()? onClose;

  /// Playing its exit animation.
  final bool closing;
  bool get dismissible => content is! ResultContent;
}

class Toast {
  const Toast(this.id, this.title, this.text, {this.closing = false});
  final int id;
  final String title, text;
  final bool closing;
}

class Overlays {
  const Overlays({this.dialogs = const [], this.toast});
  final List<DialogEntry> dialogs;
  final Toast? toast;

  DialogEntry? get top => dialogs.where((d) => !d.closing).lastOrNull;
}

final overlayProvider = NotifierProvider<OverlayViewModel, Overlays>(
  OverlayViewModel.new,
);

class OverlayViewModel extends Notifier<Overlays> {
  final _timers = Timers(), _queue = <(String, String)>[];
  int _next = 0;

  @override
  Overlays build() {
    ref.onDispose(_timers.cancel);
    return const Overlays();
  }

  int open(DialogContent content, {void Function()? onClose}) {
    final id = _next++;
    state = Overlays(
      dialogs: [
        ...state.dialogs,
        DialogEntry(id, content, onClose: onClose),
      ],
      toast: state.toast,
    );
    return id;
  }

  void close(int id) {
    final entry = state.dialogs
        .where((d) => d.id == id && !d.closing)
        .firstOrNull;
    if (entry == null) return;
    state = Overlays(
      dialogs: [
        for (final d in state.dialogs)
          d == entry ? DialogEntry(d.id, d.content, closing: true) : d,
      ],
      toast: state.toast,
    );
    _timers.after(
      260,
      () => state = Overlays(
        dialogs: [
          for (final d in state.dialogs)
            if (d.id != id) d,
        ],
        toast: state.toast,
      ),
    );
    entry.onClose?.call();
  }

  void closeAll() {
    for (final d in state.dialogs) {
      close(d.id);
    }
  }

  /// Handles a back press. True when a dialog took it.
  bool back() {
    final top = state.top;
    if (top == null) return false;
    if (top.dismissible) close(top.id);
    return true;
  }

  /// Banners wait for each other.
  void toast(String title, [String text = '']) {
    _queue.add((title, text));
    if (state.toast == null) _nextToast();
  }

  void _nextToast() {
    if (_queue.isEmpty) {
      state = Overlays(dialogs: state.dialogs);
      return;
    }
    final (title, text) = _queue.removeAt(0);
    final id = _next++;
    state = Overlays(dialogs: state.dialogs, toast: Toast(id, title, text));
    _timers.after(
      2300,
      () => state = Overlays(
        dialogs: state.dialogs,
        toast: Toast(id, title, text, closing: true),
      ),
    );
    _timers.after(2600, _nextToast);
  }
}
