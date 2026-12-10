import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/notification_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/note_repository.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/notifications/notifications_cubit.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_state.dart';
import '../../logic/theme/theme_cubit.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_snackbar.dart';
import '../widgets/common/content_sheet.dart';
import '../widgets/common/hero_section.dart';
import '../widgets/common/user_avatar.dart';
import '../widgets/numl_logo.dart';
import 'auth/login_screen.dart';
import 'my_uploads_screen.dart';
import 'upload_note_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onOpenSavedTab});

  final VoidCallback? onOpenSavedTab;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUpdatingPhoto = false;
  int _uploadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUploadCount();
  }

  Future<void> _loadUploadCount() async {
    final authState = context.read<AuthCubit>().state;
    if (authState is! Authenticated) {
      if (mounted) setState(() => _uploadCount = 0);
      return;
    }
    final uploads = await context.read<NoteRepository>().getUserUploads(
      authState.user.id,
    );
    if (mounted) setState(() => _uploadCount = uploads.length);
  }

  Future<void> _showPhotoOptions(UserModel user) async {
    final hasPhoto = user.avatarBytes != null && user.avatarBytes!.isNotEmpty;
    final choice = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(sheetCtx).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.of(sheetCtx).pop('camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.of(sheetCtx).pop('gallery'),
            ),
            if (hasPhoto)
              ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: Theme.of(sheetCtx).colorScheme.error,
                ),
                title: Text(
                  'Remove photo',
                  style: TextStyle(color: Theme.of(sheetCtx).colorScheme.error),
                ),
                onTap: () => Navigator.of(sheetCtx).pop('remove'),
              ),
          ],
        ),
      ),
    );

    if (choice == null || !mounted) return;
    if (choice == 'remove') {
      await _updateAvatar(user: user, clearAvatar: true);
      return;
    }

    final source = choice == 'camera'
        ? ImageSource.camera
        : ImageSource.gallery;
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 80,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      if (bytes.length > AppConstants.maxAvatarSizeBytes) {
        AppSnackBar.error(
          context,
          'Photo must be smaller than 3 MB.',
          aboveBottomNav: false,
        );
        return;
      }
      await _updateAvatar(user: user, bytes: bytes, path: picked.path);
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.error(
        context,
        'Could not load photo. Check camera or gallery permissions.',
        aboveBottomNav: false,
      );
    }
  }

  Future<void> _updateAvatar({
    required UserModel user,
    dynamic bytes,
    String? path,
    bool clearAvatar = false,
  }) async {
    setState(() => _isUpdatingPhoto = true);
    try {
      await context.read<AuthCubit>().updateProfile(
        fullName: user.fullName,
        rollNumber: user.rollNumber,
        department: user.department,
        semester: user.semester,
        campus: user.campus,
        avatarBytes: bytes,
        avatarPath: path,
        clearAvatar: clearAvatar,
      );
      if (!mounted) return;
      AppSnackBar.success(
        context,
        clearAvatar ? 'Profile photo removed' : 'Profile photo updated',
        aboveBottomNav: false,
      );
    } finally {
      if (mounted) setState(() => _isUpdatingPhoto = false);
    }
  }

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
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<AuthCubit>().logout();
    if (!context.mounted) return;
    AppSnackBar.info(
      context,
      'You have been logged out',
      aboveBottomNav: false,
    );
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LoginScreen(allowBack: true),
      ),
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
          SliverToBoxAdapter(
            child: _ProfileHero(
              user: user,
              isUpdatingPhoto: _isUpdatingPhoto,
              onAvatarTap: user != null ? () => _showPhotoOptions(user) : null,
            ),
          ),
          SliverToBoxAdapter(
            child: ContentSheet(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isGuest) ...[
                        _GuestPrompt(onSignIn: () => _openLogin(context)),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      _StatsCard(uploadCount: _uploadCount),
                      const SizedBox(height: AppSpacing.lg),
                      if (user != null) ...[
                        _ProfileDetails(user: user),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      const _AppearanceCard(),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Account & support',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Card(
                        child: Column(
                          children: [
                            if (user != null) ...[
                              _ActionTile(
                                icon: Icons.cloud_upload_outlined,
                                title: 'My uploads',
                                onTap: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const MyUploadsScreen(),
                                    ),
                                  );
                                  if (mounted) _loadUploadCount();
                                },
                              ),
                              const Divider(height: 1, indent: 56),
                              _ActionTile(
                                icon: Icons.add_circle_outline_rounded,
                                title: 'Upload a note',
                                onTap: () async {
                                  final uploaded = await UploadNoteScreen.open(
                                    context,
                                  );
                                  if (uploaded == true && mounted) {
                                    _loadUploadCount();
                                  }
                                },
                              ),
                              const Divider(height: 1, indent: 56),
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
                              const Divider(height: 1, indent: 56),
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
                              const Divider(height: 1, indent: 56),
                            ],
                            _ActionTile(
                              icon: Icons.bookmark_border_rounded,
                              title: 'Saved notes',
                              onTap: () {
                                Navigator.of(context).pop();
                                widget.onOpenSavedTab?.call();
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
                                  builder: (_) => const HelpSupportScreen(),
                                ),
                              ),
                            ),
                            const Divider(height: 1, indent: 56),
                            _ActionTile(
                              icon: Icons.privacy_tip_outlined,
                              title: 'Privacy',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const PrivacyScreen(),
                                ),
                              ),
                            ),
                            if (user != null) ...[
                              const Divider(height: 1, indent: 56),
                              _ActionTile(
                                icon: Icons.logout_rounded,
                                title: 'Log out',
                                onTap: () => _signOut(context),
                                destructive: true,
                              ),
                            ],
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.user,
    required this.isUpdatingPhoto,
    this.onAvatarTap,
  });

  final UserModel? user;
  final bool isUpdatingPhoto;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return HeroSection(
      assetPath: 'assets/images/profile_bg.jpg',
      scrimOpacity: 0.22,
      overlay: AppColors.heroOverlayBright,
      imageAlignment: const Alignment(0.85, 0.0),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xxl + AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppBackButton(onDarkHero: true),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Profile',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Tooltip(
                message: user != null ? 'Change profile photo' : 'Guest avatar',
                child: UserAvatar(
                  user: user,
                  radius: AppSpacing.profileAvatarRadius,
                  showCameraBadge: user != null,
                  isLoading: isUpdatingPhoto,
                  onTap: onAvatarTap,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.fullName ?? 'Guest profile',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (user != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        user!.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${user!.department} · Semester ${user!.semester} · ${user!.campus}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const NumlLogo(size: 64),
            ],
          ),
        ],
      ),
    );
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
  const _StatsCard({required this.uploadCount});

  final int uploadCount;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: BlocBuilder<SavedBloc, SavedState>(
        builder: (context, state) {
          final savedCount = state is SavedLoaded ? state.notes.length : 0;
          return Row(
            children: [
              _ProfileStat(label: 'Uploads', value: '$uploadCount'),
              Container(
                width: 1,
                height: 36,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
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
                onSelectionChanged: (selection) {
                  final next = selection.single;
                  context.read<ThemeCubit>().setThemeMode(next);
                  final label = switch (next) {
                    ThemeMode.system => 'System',
                    ThemeMode.light => 'Light',
                    ThemeMode.dark => 'Dark',
                  };
                  AppSnackBar.info(
                    context,
                    'Appearance set to $label',
                    aboveBottomNav: false,
                  );
                },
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
    final updated = await context.read<AuthCubit>().updateProfile(
      fullName: _nameController.text,
      rollNumber: _rollController.text,
      department: _department,
      semester: _semester,
      campus: _campus,
    );
    if (!mounted) return;
    if (updated != null) {
      await context.read<NotificationsCubit>().addNotification(
        userId: updated.id,
        title: 'Profile updated',
        body: 'Your NUML student details have been saved.',
        type: AppNotificationType.profile,
      );
      if (!mounted) return;
      AppSnackBar.success(
        context,
        'Profile updated successfully',
        aboveBottomNav: false,
      );
    }
    Navigator.of(context).pop();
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
            Row(
              children: [
                AppBackButton(
                  onDarkHero: false,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Edit profile',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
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
      if (!mounted) return;
      final authState = context.read<AuthCubit>().state;
      if (authState is Authenticated) {
        await context.read<NotificationsCubit>().addNotification(
          userId: authState.user.id,
          title: 'Password changed',
          body: 'Your NoteNest account password was updated.',
          type: AppNotificationType.password,
        );
      }
      if (!mounted) return;
      AppSnackBar.success(
        context,
        'Password updated successfully',
        aboveBottomNav: false,
      );
      Navigator.of(context).pop();
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackBar.error(context, error.message, aboveBottomNav: false);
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
    child: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppBackButton(
                  onDarkHero: false,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Change password',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _currentController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current password'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your current password'
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _newController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New password'),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.length < 8 ||
                    !RegExp('[A-Za-z]').hasMatch(trimmed) ||
                    !RegExp('[0-9]').hasMatch(trimmed)) {
                  return 'Use 8+ characters with a letter and number';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _confirmController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm new password',
              ),
              validator: (value) => value?.trim() != _newController.text.trim()
                  ? 'Passwords do not match'
                  : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Update password'),
              ),
            ),
          ],
        ),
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
    'How do I upload notes?',
    'Tap Upload Notes on the home screen or open My Uploads from your profile menu.',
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
    'Open Profile and choose Edit profile to update your student details or profile photo.',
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
    'Uploaded files & photos',
    'Notes you upload and your profile photo are stored locally in Hive on this device and work offline.',
  ),
  (
    'Account access',
    'Logging out clears the active session on this device. It does not erase your account or saved notes.',
  ),
];

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const _InfoPage(title: 'Help & Support', sections: _helpSections);
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const _InfoPage(title: 'Privacy', sections: _privacySections);
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({required this.title, required this.sections});

  final String title;
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: HeroSection(
            assetPath: 'assets/images/section_bg_2.jpg',
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xxl + AppSpacing.xs,
            ),
            child: Row(
              children: [
                const AppBackButton(onDarkHero: true),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: ContentSheet(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Column(
                  children: [
                    for (final (question, answer) in sections) ...[
                      Card(
                        child: ExpansionTile(
                          title: Text(question),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            0,
                            AppSpacing.md,
                            AppSpacing.md,
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(answer),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
