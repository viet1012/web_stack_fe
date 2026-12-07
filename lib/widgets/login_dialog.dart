import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/auth_store.dart';
import '../theme/dash_theme.dart';
import 'form_ui.dart';

/// Đã đăng nhập → true ngay. Chưa → mở dialog đăng nhập, trả về kết quả.
/// [reason] hiện dưới tiêu đề, vd. "Đăng nhập để thêm website".
Future<bool> ensureLoggedIn(BuildContext context, {String? reason}) async {
  if (auth.loggedIn) return true;
  final ok = await showDashDialog<bool>(
    context,
    builder: (_) => LoginDialog(reason: reason),
  );
  return ok == true;
}

enum _Mode { login, register, forgot }

/// Trạng thái kiểm tra MSNV ở form đăng ký.
enum _IdStatus { none, checking, ok, taken, notEmployee, invalid }

/// Domain email công ty (tài khoản Teams nhận mật khẩu tạm).
/// BE: app.forgot-password.email-domains.
const _emailDomain = 'spclt.com.vn';

/// Đăng nhập · Đăng ký · Quên mật khẩu (tài khoản chung S-Patrol).
class LoginDialog extends StatefulWidget {
  final String? reason;
  const LoginDialog({super.key, this.reason});

  @override
  State<LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<LoginDialog> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _email = TextEditingController();
  final _passFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final _emailFocus = FocusNode();

  _Mode _mode = _Mode.login;
  bool _show = false;
  bool _busy = false;
  String? _error;

  /// Thông báo thành công (đã gửi mật khẩu tạm) — hiện ở màn đăng nhập.
  String? _notice;

  // Kiểm tra trùng MSNV (chỉ ở chế độ đăng ký), debounce khi đang gõ.
  _IdStatus _idStatus = _IdStatus.none;
  String? _idMessage;
  Timer? _idDebounce;
  int _idSeq = 0;

  static const _minPass = 6;

  @override
  void dispose() {
    _idDebounce?.cancel();
    _user.dispose();
    _pass.dispose();
    _confirm.dispose();
    _email.dispose();
    _passFocus.dispose();
    _confirmFocus.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  bool get _register => _mode == _Mode.register;
  bool get _forgot => _mode == _Mode.forgot;

  /// MSNV đã biết chắc là không đăng ký được.
  bool get _idBlocked =>
      _idStatus == _IdStatus.taken ||
      _idStatus == _IdStatus.notEmployee ||
      _idStatus == _IdStatus.invalid;

  bool get _canSubmit {
    if (_busy || _user.text.trim().isEmpty) return false;
    return switch (_mode) {
      _Mode.login => _pass.text.isNotEmpty,
      _Mode.register =>
        _pass.text.isNotEmpty && _confirm.text.isNotEmpty && !_idBlocked,
      _Mode.forgot => _email.text.trim().isNotEmpty,
    };
  }

  void _switch(_Mode m) {
    setState(() {
      _mode = m;
      _error = null;
      _notice = null;
      _pass.clear();
      _confirm.clear();
      _show = false;
    });
    _resetIdCheck();
    if (m == _Mode.register) _checkId(immediate: true);
    if (m == _Mode.forgot && _user.text.trim().isNotEmpty) {
      _emailFocus.requestFocus();
    }
  }

  void _resetIdCheck() {
    _idDebounce?.cancel();
    _idSeq++;
    setState(() {
      _idStatus = _IdStatus.none;
      _idMessage = null;
    });
  }

  void _onUserChanged() {
    _clearMsg();
    if (_register) _checkId();
  }

  /// Gọi BE kiểm tra MSNV sau 500ms ngừng gõ (hoặc ngay khi [immediate]).
  void _checkId({bool immediate = false}) {
    _idDebounce?.cancel();
    final id = _user.text.trim();
    final seq = ++_idSeq;
    if (id.isEmpty) {
      setState(() {
        _idStatus = _IdStatus.none;
        _idMessage = null;
      });
      return;
    }
    setState(() {
      _idStatus = _IdStatus.checking;
      _idMessage = null;
    });
    _idDebounce = Timer(
      immediate ? Duration.zero : const Duration(milliseconds: 500),
      () async {
        final r = await auth.checkAccount(id);
        // Bỏ kết quả cũ (đã gõ tiếp / đổi chế độ).
        if (!mounted || seq != _idSeq || !_register) return;
        setState(() {
          if (r == null) {
            _idStatus = _IdStatus.none; // không kiểm được → BE kiểm khi bấm
            _idMessage = null;
          } else if (r.error != null) {
            _idStatus = _IdStatus.invalid;
            _idMessage = r.error;
          } else if (r.accountExists) {
            _idStatus = _IdStatus.taken;
            _idMessage =
                'MSNV ${id.toUpperCase()} đã có tài khoản. '
                'Dùng "Quên mật khẩu" nếu không nhớ mật khẩu.';
          } else if (!r.employeeExists) {
            _idStatus = _IdStatus.notEmployee;
            _idMessage = 'Không tìm thấy mã nhân viên ${id.toUpperCase()}.';
          } else {
            _idStatus = _IdStatus.ok;
            _idMessage = null;
          }
        });
      },
    );
  }

  void _clearMsg() => setState(() => _error = null);

  /// Kiểm tra phía FE trước khi gọi BE (BE vẫn kiểm lại).
  String? _validate() {
    if (_register) {
      final p = _pass.text;
      if (p.length < _minPass) return 'Mật khẩu tối thiểu $_minPass ký tự';
      if (p != p.trim()) {
        return 'Mật khẩu không được có khoảng trắng ở đầu/cuối';
      }
      if (p != _confirm.text) return 'Mật khẩu nhập lại không khớp';
    }
    if (_forgot) {
      final m = _email.text.trim().toLowerCase();
      if (!RegExp(r'^[^@\s]+@[^@\s]+$').hasMatch(m)) {
        return 'Email không hợp lệ';
      }
      if (!m.endsWith('@$_emailDomain')) {
        return 'Chỉ dùng email công ty @$_emailDomain';
      }
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final invalid = _validate();
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    switch (_mode) {
      case _Mode.login:
      case _Mode.register:
        final err = _register
            ? await auth.register(_user.text, _pass.text)
            : await auth.login(_user.text, _pass.text);
        if (!mounted) return;
        if (err == null) {
          Navigator.of(context).pop(true);
          return;
        }
        setState(() {
          _busy = false;
          _error = err;
        });
        if (!_register) {
          _passFocus.requestFocus();
          _pass.selection = TextSelection(
            baseOffset: 0,
            extentOffset: _pass.text.length,
          );
        }
      case _Mode.forgot:
        final r = await auth.forgotPassword(_user.text, _email.text);
        if (!mounted) return;
        if (r.error != null) {
          setState(() {
            _busy = false;
            _error = r.error;
          });
          return;
        }
        // Thành công → về màn đăng nhập, giữ MSNV, báo kiểm tra tin nhắn Teams.
        setState(() {
          _busy = false;
          _mode = _Mode.login;
          _notice = r.message;
          _pass.clear();
          _email.clear();
        });
        _passFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dash;

    final (
      IconData icon,
      String title,
      String subtitle,
      String action,
      String busy,
    ) = switch (_mode) {
      _Mode.login => (
        LucideIcons.logIn,
        'Đăng nhập',
        widget.reason ?? 'Dùng mã nhân viên của bạn.',
        'Đăng nhập',
        'Đang đăng nhập…',
      ),
      _Mode.register => (
        LucideIcons.userPlus,
        'Đăng ký',
        'Tạo tài khoản S-Patrol bằng mã nhân viên.',
        'Đăng ký',
        'Đang đăng ký…',
      ),
      _Mode.forgot => (
        LucideIcons.keyRound,
        'Quên mật khẩu',
        'Mật khẩu tạm sẽ được gửi qua tin nhắn Microsoft Teams của bạn.',
        'Gửi mật khẩu tạm',
        'Đang gửi…',
      ),
    };

    final eye = Tooltip(
      message: _show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu',
      child: IconButton(
        onPressed: () => setState(() => _show = !_show),
        icon: Icon(_show ? LucideIcons.eyeOff : LucideIcons.eye, size: 17),
        color: c.muted,
        visualDensity: VisualDensity.compact,
      ),
    );

    return DashDialog(
      maxWidth: 420,
      icon: icon,
      title: title,
      subtitle: subtitle,
      onClose: () => Navigator.of(context).pop(false),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            if (_mode == _Mode.login && _notice != null) ...[
              _Banner(_notice!, ok: true),
              const SizedBox(height: 14),
            ],
            const FieldLabel('Mã nhân viên'),
            DashTextField(
              controller: _user,
              autofocus: true,
              icon: LucideIcons.idCard,
              hint: 'vd. 22847',
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              onChanged: (_) => _onUserChanged(),
              onSubmitted: (_) =>
                  (_forgot ? _emailFocus : _passFocus).requestFocus(),
              error: _register && _idBlocked ? _idMessage : null,
              helper: !_register
                  ? null
                  : switch (_idStatus) {
                      _IdStatus.checking => 'Đang kiểm tra mã nhân viên…',
                      _IdStatus.ok => 'Mã nhân viên hợp lệ, có thể đăng ký.',
                      _ => null,
                    },
              suffix: _register ? _idSuffix(c) : null,
            ),
            const SizedBox(height: 16),
            if (_forgot) ...[
              const FieldLabel('Email công ty (tài khoản Teams)'),
              DashTextField(
                controller: _email,
                focusNode: _emailFocus,
                icon: LucideIcons.mail,
                hint: 'ten@$_emailDomain',
                helper:
                    'Nhập email công ty có đuôi @$_emailDomain — '
                    'mật khẩu tạm sẽ gửi qua Teams tới tài khoản này',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                onChanged: (_) => _clearMsg(),
                onSubmitted: (_) => _submit(),
              ),
            ] else ...[
              FieldLabel(
                'Mật khẩu',
                trailing: _mode == _Mode.login
                    ? _LinkText('Quên mật khẩu?', () => _switch(_Mode.forgot))
                    : null,
              ),
              DashTextField(
                controller: _pass,
                focusNode: _passFocus,
                obscure: !_show,
                icon: LucideIcons.lock,
                hint: _register ? 'Tối thiểu $_minPass ký tự' : '••••••••',
                textInputAction: _register
                    ? TextInputAction.next
                    : TextInputAction.done,
                autofillHints: [
                  _register
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                onChanged: (_) => _clearMsg(),
                onSubmitted: (_) =>
                    _register ? _confirmFocus.requestFocus() : _submit(),
                suffix: eye,
              ),
              if (_register) ...[
                const SizedBox(height: 16),
                const FieldLabel('Nhập lại mật khẩu'),
                DashTextField(
                  controller: _confirm,
                  focusNode: _confirmFocus,
                  obscure: !_show,
                  icon: LucideIcons.lockKeyhole,
                  hint: '••••••••',
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => _clearMsg(),
                  onSubmitted: (_) => _submit(),
                ),
              ],
            ],
            // Lỗi: 1 dòng nền đỏ nhạt, không popup.
            AnimatedSize(
              duration: Motion.of(context, Motion.fast),
              curve: Motion.curve,
              child: _error == null
                  ? const SizedBox(width: double.infinity, height: 0)
                  : Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: _Banner(_error!, ok: false),
                    ),
            ),
            const SizedBox(height: 20),
            DashButton(
              label: _busy ? busy : action,
              loading: _busy,
              expand: true,
              height: 44,
              onPressed: _canSubmit ? _submit : null,
            ),
            const SizedBox(height: 14),
            _footer(c),
          ],
        ),
      ),
    );
  }

  /// Icon cuối ô MSNV: xoay khi đang kiểm, ✓ hợp lệ, ✗ trùng / không có.
  Widget? _idSuffix(DashColors c) {
    final t = context.tone;
    final Widget? w = switch (_idStatus) {
      _IdStatus.checking => SizedBox(
        width: 15,
        height: 15,
        child: CircularProgressIndicator(strokeWidth: 2, color: c.muted),
      ),
      _IdStatus.ok => Icon(LucideIcons.circleCheck, size: 17, color: t.okFg),
      _IdStatus.taken ||
      _IdStatus.notEmployee ||
      _IdStatus.invalid => Icon(LucideIcons.circleX, size: 17, color: t.offFg),
      _IdStatus.none => null,
    };
    return w == null ? null : SizedBox(width: 40, child: Center(child: w));
  }

  Widget _footer(DashColors c) {
    final style = TextStyle(color: c.muted, fontSize: 12.5, height: 1.45);
    final (String text, String link, _Mode target) = switch (_mode) {
      _Mode.login => (
        'Dùng tài khoản S-Patrol. Chưa có tài khoản? ',
        'Đăng ký',
        _Mode.register,
      ),
      _Mode.register => ('Đã có tài khoản? ', 'Đăng nhập', _Mode.login),
      _Mode.forgot => ('Nhớ mật khẩu? ', 'Đăng nhập', _Mode.login),
    };
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(text, style: style),
        _LinkText(link, () => _switch(target)),
      ],
    );
  }
}

class _LinkText extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _LinkText(this.text, this.onTap);

  @override
  Widget build(BuildContext context) {
    final c = context.dash;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Text(
          text,
          style: TextStyle(
            color: c.text,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: c.muted,
          ),
        ),
      ),
    );
  }
}

/// Dòng thông báo nền nhạt: xanh = thành công, đỏ = lỗi.
class _Banner extends StatelessWidget {
  final String text;
  final bool ok;
  const _Banner(this.text, {required this.ok});

  @override
  Widget build(BuildContext context) {
    final t = context.tone;
    final fg = ok ? t.okFg : t.offFg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ok ? t.okBg : t.offBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            ok ? LucideIcons.circleCheck : LucideIcons.circleAlert,
            size: 15,
            color: fg,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: fg, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
