import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../logic/auth/auth_cubit.dart';
import '../../../logic/auth/auth_state.dart';
import '../../widgets/common/app_back_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/backdrop_image.dart';
import '../../widgets/common/fade_slide_in.dart';
import '../../widgets/notenest_logo.dart';
import '../../widgets/numl_logo.dart';
import '../main_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.allowBack = false});

  final bool allowBack;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = await context.read<AuthCubit>().login(
      email: _emailController.text,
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
    AppSnackBar.success(
      context,
      'Welcome back, ${user.fullName.split(' ').first}!',
    );
    _openDashboard();
  }

  void _continueAsGuest() {
    context.read<AuthCubit>().continueAsGuest();
    _openDashboard();
  }

  void _openDashboard() {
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
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.sm,
                        children: [
                          NoteNestLogo(
                            size: 74,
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
                            constraints: const BoxConstraints(minHeight: 470),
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
                                    'Welcome back',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'Sign in with your NUML email.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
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
                                              '^[^@]+@${RegExp.escape(AppConstants.allowedEmailDomain)}\$',
                                              caseSensitive: false,
                                            ).hasMatch(value.trim())
                                        ? 'Please use your NUML email (@${AppConstants.allowedEmailDomain})'
                                        : null,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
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
                                    validator: (value) =>
                                        value == null || value.trim().isEmpty
                                        ? 'Enter your password'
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
                                            : const Text('Sign in'),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Center(
                                    child: TextButton(
                                      onPressed: _continueAsGuest,
                                      child: const Text('Continue as guest'),
                                    ),
                                  ),
                                  Center(
                                    child: Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        const Text('New to NoteNest?'),
                                        TextButton(
                                          onPressed: () => Navigator.of(context)
                                              .push(
                                                MaterialPageRoute<void>(
                                                  builder: (_) =>
                                                      const RegisterScreen(
                                                        allowBack: true,
                                                      ),
                                                ),
                                              ),
                                          child: const Text('Create account'),
                                        ),
                                      ],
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
