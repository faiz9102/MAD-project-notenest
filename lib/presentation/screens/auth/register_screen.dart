import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../logic/auth/auth_cubit.dart';
import '../../../logic/auth/auth_state.dart';
import '../../widgets/common/backdrop_image.dart';
import '../../widgets/common/fade_slide_in.dart';
import '../../widgets/notenest_logo.dart';
import '../../widgets/numl_logo.dart';
import 'login_screen.dart';
import '../main_shell.dart';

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
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _rollController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  int? _semester;
  String? _department;
  String? _campus;
  bool _hidePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _rollController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  int get _passwordStrength {
    final password = _passwordController.text;
    return (password.length >= 8 ? 1 : 0) +
        (RegExp('[A-Za-z]').hasMatch(password) ? 1 : 0) +
        (RegExp('[0-9]').hasMatch(password) ? 1 : 0);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = await context.read<AuthCubit>().register(
      fullName: _nameController.text,
      email: _emailController.text,
      rollNumber: _rollController.text,
      department: _department!,
      semester: _semester!,
      campus: _campus!,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (user == null) {
      final state = context.read<AuthCubit>().state;
      if (state is AuthError) _showMessage(state.message);
      return;
    }
    _showMessage('Welcome to NoteNest, ${user.fullName.split(' ').first}!');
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BackdropImage(
      assetPath: 'assets/images/auth_bg.jpg',
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                children: [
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
                  FadeSlideIn(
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
                              'Join the NUML student community',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Create your student account.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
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
                            TextFormField(
                              controller: _rollController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                labelText: 'Roll / Registration number',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Enter your roll or registration number'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: _department,
                              decoration: const InputDecoration(
                                labelText: 'Department',
                              ),
                              items: AppConstants.departments
                                  .map(
                                    (department) => DropdownMenuItem(
                                      value: department,
                                      child: Text(department),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => _department = value),
                              validator: (value) =>
                                  value == null ? 'Choose a department' : null,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<int>(
                              isExpanded: true,
                              initialValue: _semester,
                              decoration: const InputDecoration(
                                labelText: 'Semester',
                              ),
                              items: AppConstants.semesters
                                  .map(
                                    (semester) => DropdownMenuItem(
                                      value: semester,
                                      child: Text('Semester $semester'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => _semester = value),
                              validator: (value) =>
                                  value == null ? 'Choose your semester' : null,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: _campus,
                              decoration: const InputDecoration(
                                labelText: 'Campus',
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
                              validator: (value) =>
                                  value == null ? 'Choose your campus' : null,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _hidePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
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
                              validator: (value) =>
                                  value == null ||
                                      value.length < 8 ||
                                      !RegExp('[A-Za-z]').hasMatch(value) ||
                                      !RegExp('[0-9]').hasMatch(value)
                                  ? 'Use at least 8 characters with a letter and a number'
                                  : null,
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
                                  value != _passwordController.text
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
                                          child: CircularProgressIndicator(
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
                                onPressed: () => Navigator.of(context)
                                    .pushReplacement<void, void>(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const LoginScreen(),
                                      ),
                                    ),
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
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
