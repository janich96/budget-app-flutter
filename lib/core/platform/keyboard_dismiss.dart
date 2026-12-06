import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// iPhone: касание мимо поля ввода убирает клавиатуру, как в приложениях iOS.
/// Цифровая клавиатура для сумм там без кнопки «Готово», и иначе её не закрыть.
/// Прокрутка клавиатуру не убирает: срабатывает только касание без сдвига.
///
/// Во Flutter это поведение полей задаётся действиями [EditableTextTapOutsideIntent]
/// и [EditableTextTapUpOutsideIntent] — здесь они переопределены для всего приложения.
/// На Android у цифровой клавиатуры своя кнопка «Готово», там всё как в системе.
class DismissKeyboardOnTapOutside extends StatefulWidget {
  final Widget child;

  const DismissKeyboardOnTapOutside({super.key, required this.child});

  @override
  State<DismissKeyboardOnTapOutside> createState() => _DismissKeyboardOnTapOutsideState();
}

class _DismissKeyboardOnTapOutsideState extends State<DismissKeyboardOnTapOutside> {
  Offset? _down;

  Object? _onDown(EditableTextTapOutsideIntent intent) {
    final event = intent.pointerDownEvent;
    if (event.kind == PointerDeviceKind.touch) {
      _down = event.position;
    } else {
      // Мышь и трекпад на iPad — как во Flutter по умолчанию: поле сразу теряет фокус.
      intent.focusNode.unfocus();
    }
    return null;
  }

  Object? _onUp(EditableTextTapUpOutsideIntent intent) {
    final down = _down;
    _down = null;
    if (down != null && (intent.pointerUpEvent.position - down).distance < kTouchSlop) {
      intent.focusNode.unfocus();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return widget.child;
    return Actions(
      actions: {
        EditableTextTapOutsideIntent: CallbackAction<EditableTextTapOutsideIntent>(onInvoke: _onDown),
        EditableTextTapUpOutsideIntent: CallbackAction<EditableTextTapUpOutsideIntent>(onInvoke: _onUp),
      },
      child: widget.child,
    );
  }
}
