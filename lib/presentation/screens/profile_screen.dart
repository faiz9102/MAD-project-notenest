import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_state.dart';
import '../../logic/theme/theme_cubit.dart';
import '../widgets/common/backdrop_image.dart';
import '../widgets/numl_logo.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onOpenSavedTab});

  final VoidCallback? onOpenSavedTab;

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can sign in again with your NUML account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<AuthCubit>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is Authenticated ? authState.user : null;
    final isGuest = user == null;
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _ProfileHero(user: user)),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            sliver: SliverList.list(
              children: [
                if (isGuest) _GuestPrompt(onSignIn: () => _openLogin(context)),
                _StatsCard(),
                const SizedBox(height: AppSpacing.lg),
                if (user != null) ...[
                  _ProfileDetails(user: user),
                  const SizedBox(height: AppSpacing.lg),
                ],
                _AppearanceCard(),
                const SizedBox(height: AppSpacing.lg),
                Text('Account & support', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Column(
                    children: [
                      if (user != null)
                        _ActionTile(
                          icon: Icons.edit_outlined,
                          title: 'Edit profile',
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (_) => _EditProfileSheet(user: user),
                          ),
                        ),
                      if (user != null) const Divider(height: 1, indent: 56),
                      if (user != null)
                        _ActionTile(
                          icon: Icons.lock_outline,
                          title: 'Change password',
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (_) => const _ChangePasswordSheet(),
                          ),
                        ),
                      if (user != null) const Divider(height: 1, indent: 56),
                      _ActionTile(
                        icon: Icons.bookmark_border_rounded,
                        title: 'Saved notes',
                        onTap: () {
                          Navigator.of(context).pop();
                          onOpenSavedTab?.call();
                        },
                      ),
                      const Divider(height: 1, indent: 56),
                      _ActionTile(
                        icon: Icons.info_outline_rounded,
                        title: 'About NoteNest',
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: AppConstants.appName,
                          applicationVersion: '1.0.0',
                          applicationIcon: const NumlLogo(size: 40),
                          children: const [
                            Text(
                              'A NUML student-powered space for sharing study resources.',
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Text(
                              'Made for the students of the National University of Modern Languages.',
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, indent: 56),
                      _ActionTile(
                        icon: Icons.help_outline_rounded,
                        title: 'Help & FAQ',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const _InfoPage(
                              title: 'Help & FAQ',
                              sections: _helpSections,
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 1, indent: 56),
                      _ActionTile(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const _InfoPage(
                              title: 'Privacy',
                              sections: _privacySections,
                            ),
                          ),
                        ),
                      ),
                      if (user != null) const Divider(height: 1, indent: 56),
                      if (user != null)
                        _ActionTile(
                          icon: Icons.logout_rounded,
                          title: 'Log out',
                          onTap: () => _signOut(context),
                          destructive: true,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Made for the students of the National University of Modern Languages.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 224,
    child: BackdropImage(
      assetPath: 'assets/images/profile_bg.jpg',
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: AppSpacing.profileAvatarRadius,
                backgroundColor: AppColors.surfaceElevated,
                child: Text(
                  _initials(user?.fullName ?? 'Guest'),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.fullName ?? 'Guest profile',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: AppColors.textPrimary),
                    ),
                    if (user != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        user!.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${user!.department} · Semester ${user!.semester} · ${user!.campus}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const NumlLogo(size: 44),
            ],
          ),
        ),
      ),
    ),
  );

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    return words.take(2).map((word) => word[0].toUpperCase()).join();
  }
}

class _GuestPrompt extends StatelessWidget {
  const _GuestPrompt({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(
        Icons.lock_open_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: const Text('Sign in to unlock your account features'),
      subtitle: const Text('Your saved notes stay available as a guest.'),
      trailing: const Icon(Icons.arrow_forward_rounded),
      onTap: onSignIn,
    ),
  );
}

class _StatsCard extends StatelessWidget {
  const _StatsCard();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: BlocBuilder<SavedBloc, SavedState>(
        builder: (context, state) {
          final savedCount = state is SavedLoaded ? state.notes.length : 0;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ProfileStat(label: 'Saved resources', value: '$savedCount'),
            ],
          );
        },
      ),
    ),
  );
}

class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        _DataTile(label: 'Roll number', value: user.rollNumber),
        const Divider(height: 1, indent: 56),
        _DataTile(label: 'Department', value: user.department),
        const Divider(height: 1, indent: 56),
        _DataTile(label: 'Semester', value: '${user.semester}'),
        const Divider(height: 1, indent: 56),
        _DataTile(label: 'Campus', value: user.campus),
      ],
    ),
  );
}

class _DataTile extends StatelessWidget {
  const _DataTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    trailing: Text(
      value,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.settings_suggest_outlined),
                    label: Text('System'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('Dark'),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) =>
                    context.read<ThemeCubit>().setThemeMode(selection.single),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(
      icon,
      color: destructive ? Theme.of(context).colorScheme.error : null,
    ),
    title: Text(
      title,
      style: destructive
          ? TextStyle(color: Theme.of(context).colorScheme.error)
          : null,
    ),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    ),
  );
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.user});

  final UserModel user;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _rollController;
  late String _department;
  late int _semester;
  late String _campus;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.fullName);
    _rollController = TextEditingController(text: widget.user.rollNumber);
    _department = widget.user.department;
    _semester = widget.user.semester;
    _campus = widget.user.campus;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthCubit>().updateProfile(
      fullName: _nameController.text,
      rollNumber: _rollController.text,
      department: _department,
      semester: _semester,
      campus: _campus,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit profile', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (value) => value == null || value.trim().length < 3
                  ? 'Enter at least 3 characters'
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _rollController,
              decoration: const InputDecoration(
                labelText: 'Roll / Registration number',
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            _DepartmentDropdown(
              value: _department,
              onChanged: (value) => setState(() => _department = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            _SemesterDropdown(
              value: _semester,
              onChanged: (value) => setState(() => _semester = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            _CampusDropdown(
              value: _campus,
              onChanged: (value) => setState(() => _campus = value),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _save, child: const Text('Save')),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await context.read<AuthCubit>().changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (mounted) Navigator.of(context).pop();
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Change password',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _currentController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Current password'),
            validator: (value) => value == null || value.isEmpty
                ? 'Enter your current password'
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _newController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New password'),
            validator: (value) =>
                value == null ||
                    value.length < 8 ||
                    !RegExp('[A-Za-z]').hasMatch(value) ||
                    !RegExp('[0-9]').hasMatch(value)
                ? 'Use 8+ characters with a letter and number'
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _confirmController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Confirm new password',
            ),
            validator: (value) =>
                value != _newController.text ? 'Passwords do not match' : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const CircularProgressIndicator()
                  : const Text('Update password'),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DepartmentDropdown extends StatelessWidget {
  const _DepartmentDropdown({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    isExpanded: true,
    initialValue: value,
    decoration: const InputDecoration(labelText: 'Department'),
    items: AppConstants.departments
        .map((item) => DropdownMenuItem<String>(value: item, child: Text(item)))
        .toList(),
    onChanged: (item) {
      if (item != null) onChanged(item);
    },
  );
}

class _SemesterDropdown extends StatelessWidget {
  const _SemesterDropdown({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<int>(
    isExpanded: true,
    initialValue: value,
    decoration: const InputDecoration(labelText: 'Semester'),
    items: AppConstants.semesters
        .map(
          (item) =>
              DropdownMenuItem<int>(value: item, child: Text('Semester $item')),
        )
        .toList(),
    onChanged: (item) {
      if (item != null) onChanged(item);
    },
  );
}

class _CampusDropdown extends StatelessWidget {
  const _CampusDropdown({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    isExpanded: true,
    initialValue: value,
    decoration: const InputDecoration(labelText: 'Campus'),
    items: AppConstants.campuses
        .map((item) => DropdownMenuItem<String>(value: item, child: Text(item)))
        .toList(),
    onChanged: (item) {
      if (item != null) onChanged(item);
    },
  );
}

const _helpSections = [
  (
    'Who can create an account?',
    'Students with an email address ending in @numl.edu.pk can register.',
  ),
  (
    'How do I save a note?',
    'Open a note and use the bookmark action to add it to Saved.',
  ),
  (
    'How do I find course materials?',
    'Search by title or browse semesters and courses in Directory.',
  ),
  (
    'Can I change my profile details?',
    'Open Profile and choose Edit profile to update your student details.',
  ),
  (
    'How do I change the app appearance?',
    'Choose System, Light or Dark under Profile → Appearance.',
  ),
];

const _privacySections = [
  (
    'Local account storage',
    'Your account details are stored on this device. Your password is stored as a salted hash, not as plain text.',
  ),
  (
    'Account access',
    'Logging out clears the active session on this device. It does not erase your account or saved notes.',
  ),
];

class _InfoPage extends StatelessWidget {
  const _InfoPage({required this.title, required this.sections});

  final String title;
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        for (final (question, answer) in sections)
          Card(
            child: ExpansionTile(
              title: Text(question),
              childrenPadding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              children: [Text(answer)],
            ),
          ),
      ],
    ),
  );
}
