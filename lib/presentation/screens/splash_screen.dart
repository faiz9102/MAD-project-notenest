import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../widgets/common/backdrop_image.dart';
import '../widgets/notenest_logo.dart';
import '../widgets/numl_logo.dart';
import 'auth/login_screen.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _progress;
  late final Animation<double> _scale;
  late final Animation<double> _markDraw;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<Offset> _wordmarkOffset;
  bool _disableAnimations = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(vsync: this, duration: AppMotion.hero)
      ..forward();
    _progress = AnimationController(vsync: this, duration: AppMotion.splash)
      ..forward();
    _scale = Tween<double>(
      begin: 0.7,
      end: 1,
    ).animate(CurvedAnimation(parent: _entrance, curve: AppMotion.pop));
    _markDraw = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.1, 0.82, curve: Curves.easeInOut),
    );
    _wordmarkOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.38, 0.88, curve: Curves.easeOut),
    );
    _wordmarkOffset =
        Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.35, 0.9, curve: AppMotion.easeOutCubic),
          ),
        );
    unawaited(_openHome());
  }

  Future<void> _openHome() async {
    final authCubit = context.read<AuthCubit>();
    final authReady =
        authCubit.state is AuthInitial || authCubit.state is AuthLoading
        ? authCubit.stream.firstWhere(
            (state) => state is! AuthInitial && state is! AuthLoading,
          )
        : Future<AuthState>.value(authCubit.state);
    await Future.wait([
      Future<void>.delayed(
        _disableAnimations ? Duration.zero : AppMotion.splash,
      ),
      authReady,
    ]);
    if (!mounted) return;
    final destination = authCubit.state is Authenticated
        ? const MainShell()
        : const LoginScreen();
    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => destination,
        transitionDuration: _disableAnimations ? Duration.zero : AppMotion.slow,
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.025),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: AppMotion.easeOutCubic,
                  ),
                ),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _entrance.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (_disableAnimations) {
      _entrance.value = 1;
      _progress.value = 1;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Stack(
      fit: StackFit.expand,
      children: [
        const BackdropImage(
          assetPath: 'assets/images/auth_bg.jpg',
          kenBurns: true,
        ),
        SafeArea(
          child: Column(
            children: [
              const Spacer(),
              AnimatedBuilder(
                animation: _entrance,
                builder: (context, child) => Transform.scale(
                  scale: MediaQuery.disableAnimationsOf(context)
                      ? 1
                      : _scale.value,
                  child: child,
                ),
                child: AnimatedBuilder(
                  animation: _entrance,
                  builder: (context, _) => Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryAccent.withValues(
                            alpha: 0.08 + (_entrance.value * 0.12),
                          ),
                          blurRadius: 24 + (_entrance.value * 28),
                          spreadRadius: 2 + (_entrance.value * 6),
                        ),
                      ],
                    ),
                    child: NoteNestLogo(
                      size: 112,
                      showWordmark: false,
                      markAnimation: _markDraw,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              FadeTransition(
                opacity: _wordmarkOpacity,
                child: SlideTransition(
                  position: _wordmarkOffset,
                  child: const NoteNestLogo(
                    showMark: false,
                    showTagline: true,
                    wordmarkColor: AppColors.textPrimary,
                    taglineColor: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const NumlLogo(size: 38),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  0,
                  AppSpacing.xxl,
                  AppSpacing.xl,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
                  child: AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) => LinearProgressIndicator(
                      value: _progress.value,
                      minHeight: 3,
                      color: AppColors.primaryAccent,
                      backgroundColor: AppColors.textPrimary.withValues(
                        alpha: 0.14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
