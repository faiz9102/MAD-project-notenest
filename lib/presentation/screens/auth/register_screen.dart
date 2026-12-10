import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/notification_model.dart';
import '../../../logic/auth/auth_cubit.dart';
import '../../../logic/auth/auth_state.dart';
import '../../../logic/notifications/notifications_cubit.dart';
import '../../widgets/common/app_back_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/backdrop_image.dart';
import '../../widgets/common/fade_slide_in.dart';
import '../../widgets/notenest_logo.dart';
import '../../widgets/numl_logo.dart';
import '../main_shell.dart';
import 'login_screen.dart';

class _PasswordStrength extends StatelessWidget {
  const _PasswordStrength({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (value) {
      3 => AppColors.success,
      2 => AppColors.warning,
      _ => theme.colorScheme.error,
    };
    final label = switch (value) {
      3 => 'Strong password',
      2 => 'Almost there: use 8+ characters, letters and numbers',
      _ => 'Use 8+ characters with a letter and number',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
          child: LinearProgressIndicator(
            value: value / 3,
            minHeight: AppSpacing.xxs,
            color: color,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
      ],
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.allowBack = false});

  final bool allowBack;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _campus;
  bool _hidePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  int get _passwordStrength {
    final password = _passwordController.text.trim();
    return (password.length >= 8 ? 1 : 0) +
        (RegExp('[A-Za-z]').hasMatch(password) ? 1 : 0) +
        (RegExp('[0-9]').hasMatch(password) ? 1 : 0);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = await context.read<AuthCubit>().register(
      fullName: _nameController.text,
      email: _emailController.text,
      campus: _campus!,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (user == null) {
      final state = context.read<AuthCubit>().state;
      if (state is AuthError) {
        AppSnackBar.error(context, state.message, aboveBottomNav: false);
      }
      return;
    }

    final firstName = user.fullName.split(' ').first;
    await context.read<NotificationsCubit>().addNotification(
      userId: user.id,
      title: 'Welcome to NoteNest, $firstName!',
      body: 'Your NUML account is ready. Explore notes, past papers, and share your own study resources.',
      type: AppNotificationType.welcome,
    );
    if (!mounted) return;

    AppSnackBar.success(context, 'Welcome to NoteNest, $firstName!');
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  void _continueAsGuest() {
    context.read<AuthCubit>().continueAsGuest();
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final showBack = widget.allowBack || Navigator.of(context).canPop();
    return Scaffold(
      body: BackdropImage(
        assetPath: 'assets/images/auth_bg.jpg',
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  children: [
                    if (showBack)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: AppSpacing.md,
                            top: AppSpacing.xs,
                          ),
                          child: AppBackButton(onDarkHero: true),
                        ),
                      ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.sm,
                        children: [
                          NoteNestLogo(
                            size: 62,
                            showTagline: true,
                            wordmarkColor: AppColors.white,
                            taglineColor: AppColors.brandLight,
                          ),
                          NumlLogo(),
                        ],
                      ),
                    ),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: FadeSlideIn(
                          index: 1,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(AppSpacing.largeRadius),
                              ),
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Create account',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  TextFormField(
                                    controller: _nameController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'Full name',
                                      prefixIcon: Icon(Icons.person_outline),
                                    ),
                                    validator: (value) =>
                                        value == null || value.trim().length < 3
                                        ? 'Enter at least 3 characters'
                                        : null,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: const InputDecoration(
                                      labelText: 'NUML email',
                                      prefixIcon: Icon(Icons.email_outlined),
                                    ),
                                    validator: (value) =>
                                        value == null ||
                                            !RegExp(
                                              '^[A-Za-z0-9._%+-]+@${RegExp.escape(AppConstants.allowedEmailDomain)}\$',
                                              caseSensitive: false,
                                            ).hasMatch(value.trim())
                                        ? 'Please use your NUML email (@${AppConstants.allowedEmailDomain})'
                                        : null,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  DropdownButtonFormField<String>(
                                    isExpanded: true,
                                    initialValue: _campus,
                                    decoration: const InputDecoration(
                                      labelText: 'Campus',
                                      prefixIcon: Icon(
                                        Icons.location_on_outlined,
                                      ),
                                    ),
                                    items: AppConstants.campuses
                                        .map(
                                          (campus) => DropdownMenuItem(
                                            value: campus,
                                            child: Text(campus),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) =>
                                        setState(() => _campus = value),
                                    validator: (value) => value == null
                                        ? 'Choose your campus'
                                        : null,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _hidePassword,
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      prefixIcon: const Icon(
                                        Icons.lock_outline,
                                      ),
                                      suffixIcon: IconButton(
                                        tooltip: _hidePassword
                                            ? 'Show password'
                                            : 'Hide password',
                                        onPressed: () => setState(
                                          () => _hidePassword = !_hidePassword,
                                        ),
                                        icon: Icon(
                                          _hidePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                    ),
                                    onChanged: (_) => setState(() {}),
                                    validator: (value) {
                                      final trimmed = value?.trim() ?? '';
                                      if (trimmed.length < 8 ||
                                          !RegExp('[A-Za-z]')
                                              .hasMatch(trimmed) ||
                                          !RegExp('[0-9]').hasMatch(trimmed)) {
                                        return 'Use at least 8 characters with a letter and a number';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  _PasswordStrength(value: _passwordStrength),
                                  const SizedBox(height: AppSpacing.sm),
                                  TextFormField(
                                    controller: _confirmController,
                                    obscureText: _hidePassword,
                                    decoration: const InputDecoration(
                                      labelText: 'Confirm password',
                                      prefixIcon: Icon(Icons.lock_outline),
                                    ),
                                    validator: (value) =>
                                        value?.trim() !=
                                            _passwordController.text.trim()
                                        ? 'Passwords do not match'
                                        : null,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  SizedBox(
                                    width: double.infinity,
                                    child: BlocBuilder<AuthCubit, AuthState>(
                                      builder: (context, state) => FilledButton(
                                        onPressed: state is AuthLoading
                                            ? null
                                            : _submit,
                                        child: state is AuthLoading
                                            ? const SizedBox.square(
                                                dimension: AppSpacing.md,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : const Text('Create account'),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: TextButton(
                                      onPressed: _continueAsGuest,
                                      child: const Text('Continue as guest'),
                                    ),
                                  ),
                                  Center(
                                    child: TextButton(
                                      onPressed: () {
                                        if (Navigator.of(context).canPop()) {
                                          Navigator.of(context).pop();
                                        } else {
                                          Navigator.of(context)
                                              .pushReplacement<void, void>(
                                                MaterialPageRoute<void>(
                                                  builder: (_) =>
                                                      const LoginScreen(),
                                                ),
                                              );
                                        }
                                      },
                                      child: const Text(
                                        'Already have an account? Sign in',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
