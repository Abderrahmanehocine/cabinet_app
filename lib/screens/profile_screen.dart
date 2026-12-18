import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _hide = true;

  static const _roles = {
    'admin': 'Administrateur / Secrétaire',
    'doctor': 'Médecin',
    'patient': 'Patient',
  };

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guard(
      context,
      () => api.put(
        '/me/password',
        body: {
          'current_password': _current.text,
          'password': _new.text,
          'password_confirmation': _confirm.text,
        },
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _current.clear();
      _new.clear();
      _confirm.clear();
      Navigator.of(context).pop();
      snack(context, context.tr('Mot de passe modifié.'));
    }
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final second = parts.length > 1 ? parts.last[0] : '';
    return (first + second).toUpperCase();
  }

  Future<void> _openLanguageSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sheetContext.tr('Sélectionnez une langue'),
                style: Theme.of(sheetContext).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              for (final option in const [
                (Locale('en'), 'English', 'EN'),
                (Locale('fr'), 'Français', 'FR'),
                (Locale('ar'), 'العربية', 'AR'),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color:
                            localeController.locale?.languageCode ==
                                option.$1.languageCode
                            ? kTeal
                            : Theme.of(sheetContext).dividerColor,
                      ),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: kTeal.withValues(alpha: 0.12),
                      foregroundColor: kTeal,
                      child: Text(
                        option.$3,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    title: Text(
                      sheetContext.tr(option.$2),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing:
                        localeController.locale?.languageCode ==
                            option.$1.languageCode
                        ? const Icon(Icons.check_circle_rounded, color: kTeal)
                        : null,
                    onTap: () async {
                      await localeController.setLocale(option.$1);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPasswordSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    sheetContext.tr('Changer le mot de passe'),
                    style: Theme.of(sheetContext).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    sheetContext.tr('Mettre à jour votre mot de passe'),
                    style: Theme.of(sheetContext).textTheme.bodyMedium
                        ?.copyWith(
                          color: Theme.of(sheetContext).colorScheme.onSurface
                              .withValues(alpha: 0.62),
                        ),
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _current,
                    obscureText: _hide,
                    validator: requiredRule,
                    decoration: brandInput(
                      sheetContext.tr('Mot de passe actuel'),
                      icon: Icons.key_rounded,
                      suffix: IconButton(
                        tooltip: sheetContext.tr(
                          _hide ? 'Afficher' : 'Masquer',
                        ),
                        icon: Icon(
                          _hide
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _new,
                    obscureText: _hide,
                    validator: passwordRule,
                    decoration: brandInput(
                      sheetContext.tr('Nouveau mot de passe'),
                      icon: Icons.lock_outline_rounded,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _confirm,
                    obscureText: _hide,
                    validator: (v) => v != _new.text
                        ? sheetContext.tr('Les mots de passe diffèrent')
                        : null,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) {
                      if (!_busy) _changePassword();
                    },
                    decoration: brandInput(
                      sheetContext.tr('Confirmer'),
                      icon: Icons.check_circle_outline_rounded,
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    style: brandButton,
                    onPressed: _busy ? null : _changePassword,
                    child: _busy
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(sheetContext.tr('Enregistrer')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _profileCard(Map<String, dynamic> user) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: themeController.isDark
              ? [const Color(0xFF173E3D), const Color(0xFF0F766E)]
              : [kInk, kTeal],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 82,
                height: 82,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: kMint,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.32),
                    width: 3,
                  ),
                ),
                child: Text(
                  _initials(auth.name),
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            auth.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${user['email']}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 15,
                  color: kMint,
                ),
                const SizedBox(width: 7),
                Text(
                  context.tr(_roles[auth.role] ?? auth.role),
                  style: const TextStyle(
                    color: kMint,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsCard() {
    final theme = Theme.of(context);
    final currentLanguage = switch (localeController.locale?.languageCode) {
      'en' => context.tr('English'),
      'ar' => context.tr('العربية'),
      _ => context.tr('Français'),
    };

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        children: [
          _settingTile(
            icon: Icons.language_rounded,
            title: context.tr('Langue'),
            subtitle: currentLanguage,
            onTap: _openLanguageSheet,
          ),
          Divider(
            height: 1,
            indent: 68,
            endIndent: 18,
            color: theme.dividerColor,
          ),
          _settingTile(
            icon: Icons.dark_mode_outlined,
            title: context.tr('Mode sombre'),
            subtitle: context.tr('Activer le thème sombre'),
            trailing: Switch.adaptive(
              value: themeController.isDark,
              onChanged: (value) async {
                await themeController.setDark(value);
                appRestartController.restart();
              },
              activeThumbColor: kTeal,
            ),
          ),
          Divider(
            height: 1,
            indent: 68,
            endIndent: 18,
            color: theme.dividerColor,
          ),
          _settingTile(
            icon: Icons.lock_outline_rounded,
            title: context.tr('Changer le mot de passe'),
            subtitle: context.tr('Mettre à jour votre mot de passe'),
            onTap: _openPasswordSheet,
          ),
          Divider(
            height: 1,
            indent: 68,
            endIndent: 18,
            color: theme.dividerColor,
          ),
          _settingTile(
            icon: Icons.logout_rounded,
            title: context.tr('Se déconnecter'),
            subtitle: context.tr('Votre compte'),
            iconColor: theme.colorScheme.error,
            onTap: () => auth.logout(),
          ),
        ],
      ),
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
    Color? iconColor,
  }) {
    final theme = Theme.of(context);
    final color = iconColor ?? kTeal;
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.11),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 21, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
            fontSize: 12.5,
          ),
        ),
        trailing:
            trailing ??
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
            ),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = auth.user!;
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
            children: [
              Text(
                context.tr('Mon profil'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('Personnalisez votre expérience'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
                ),
              ),
              const SizedBox(height: 22),
              _profileCard(u),
              const SizedBox(height: 26),
              Text(
                context.tr('Paramètres'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              _settingsCard(),
            ],
          ),
        ),
      ),
    );
  }
}
