import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/auth_store.dart';
import '../theme/dash_theme.dart';
import 'form_ui.dart';

/// Mở dialog đổi mật khẩu. Trả về true nếu đã đổi.
Future<bool> showChangePasswordDialog(BuildContext context) async {
  final ok = await showDashDialog<bool>(
    context,
    builder: (_) => const ChangePasswordDialog(),
  );
  return ok == true;
}

/// Đổi mật khẩu tài khoản S-Patrol (dùng sau khi nhận mật khẩu tạm).
class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  final _newFocus = FocusNode();
  final _confirmFocus = FocusNode();
  bool _show = false;
  bool _busy = false;
  String? _error;

  static const _minPass = 6;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    _newFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_busy &&
      _old.text.isNotEmpty &&
      _new.text.isNotEmpty &&
      _confirm.text.isNotEmpty;

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final p = _new.text;
    String? err;
    if (p.length < _minPass) {
      err = 'Mật khẩu mới tối thiểu $_minPass ký tự';
    } else if (p != p.trim()) {
      err = 'Mật khẩu không được có khoảng trắng ở đầu/cuối';
    } else if (p == _old.text) {
      err = 'Mật khẩu mới phải khác mật khẩu hiện tại';
    } else if (p != _confirm.text) {
      err = 'Mật khẩu nhập lại không khớp';
    }
    if (err != null) {
      setState(() => _error = err);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final res = await auth.changePassword(_old.text, p);
    if (!mounted) return;
    if (res == null) {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(const SnackBar(content: Text('Đã đổi mật khẩu')));
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = res;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    final t = context.tone;

    final eye = Tooltip(
      message: _show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu',
      child: IconButton(
        onPressed: () => setState(() => _show = !_show),
        icon: Icon(_show ? LucideIcons.eyeOff : LucideIcons.eye, size: 17),
        color: c.muted,
        visualDensity: VisualDensity.compact,
      ),
    );

    void clear(_) => setState(() => _error = null);

    return DashDialog(
      maxWidth: 420,
      icon: LucideIcons.keyRound,
      title: 'Đổi mật khẩu',
      subtitle:
          'Áp dụng cho tài khoản S-Patrol của ${auth.user?.username ?? ''}.',
      onClose: () => Navigator.of(context).pop(false),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            const FieldLabel('Mật khẩu hiện tại'),
            DashTextField(
              controller: _old,
              autofocus: true,
              obscure: !_show,
              icon: LucideIcons.lock,
              hint: 'Mật khẩu đang dùng / mật khẩu tạm',
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.password],
              onChanged: clear,
              onSubmitted: (_) => _newFocus.requestFocus(),
              suffix: eye,
            ),
            const SizedBox(height: 16),
            const FieldLabel('Mật khẩu mới'),
            DashTextField(
              controller: _new,
              focusNode: _newFocus,
              obscure: !_show,
              icon: LucideIcons.lockKeyhole,
              hint: 'Tối thiểu $_minPass ký tự',
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: clear,
              onSubmitted: (_) => _confirmFocus.requestFocus(),
            ),
            const SizedBox(height: 16),
            const FieldLabel('Nhập lại mật khẩu mới'),
            DashTextField(
              controller: _confirm,
              focusNode: _confirmFocus,
              obscure: !_show,
              icon: LucideIcons.lockKeyhole,
              hint: '••••••••',
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: clear,
              onSubmitted: (_) => _submit(),
            ),
            AnimatedSize(
              duration: Motion.of(context, Motion.fast),
              curve: Motion.curve,
              child: _error == null
                  ? const SizedBox(width: double.infinity, height: 0)
                  : Container(
                      margin: const EdgeInsets.only(top: 14),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: t.offBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.circleAlert,
                            size: 15,
                            color: t.offFg,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(color: t.offFg, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 20),
            DashButton(
              label: _busy ? 'Đang lưu…' : 'Đổi mật khẩu',
              loading: _busy,
              expand: true,
              height: 44,
              onPressed: _canSubmit ? _submit : null,
            ),
            const SizedBox(height: 12),
            Text(
              'Mật khẩu mới dùng chung cho S-Patrol và các app dùng tài khoản này.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.muted, fontSize: 12, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
