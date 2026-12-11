
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/security_cubit.dart';
import '../cubits/security_state.dart';
import '../utils/app_theme.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';

  // ==========================================
  // HANDLE NUMBER INPUT
  // ==========================================

  Future<void> _addNumber(String number) async {
    final cubit = context.read<SecurityCubit>();

    if (cubit.state.isLoading ||
        cubit.state.isBiometricLoading ||
        cubit.state.lockoutRemaining > 0 ||
        _pin.length >= 4) {
      return;
    }

    cubit.clearMessages();

    setState(() {
      _pin += number;
    });

    if (_pin.length == 4) {
      final success = await cubit.unlock(_pin);

      if (!mounted) return;

      if (!success) {
        setState(() {
          _pin = '';
        });
      }
    }
  }

  // ==========================================
  // DELETE LAST NUMBER
  // ==========================================

  void _deleteNumber() {
    final state =
        context.read<SecurityCubit>().state;

    if (state.isLoading ||
        state.isBiometricLoading ||
        state.lockoutRemaining > 0 ||
        _pin.isEmpty) {
      return;
    }

    setState(() {
      _pin = _pin.substring(
        0,
        _pin.length - 1,
      );
    });
  }

  // ==========================================
  // BIOMETRIC AUTHENTICATION
  // ==========================================

  Future<void> _unlockWithBiometric() async {
    final cubit = context.read<SecurityCubit>();

    if (cubit.state.isLoading ||
        cubit.state.isBiometricLoading ||
        cubit.state.lockoutRemaining > 0 ||
        !cubit.state.isBiometricEnabled) {
      return;
    }

    cubit.clearMessages();

    setState(() {
      _pin = '';
    });

    await cubit.unlockWithBiometric();
  }

  // ==========================================
  // MAIN PIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      AppTheme.pageBackground(context),

      body: SafeArea(
        child: BlocBuilder<
            SecurityCubit, SecurityState>(

          builder: (context, state) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),

                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                      (constraints.maxHeight - 48)
                          .clamp(0.0, double.infinity)
                          .toDouble(),
                    ),

                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                        const BoxConstraints(
                          maxWidth: 340,
                        ),

                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,

                          crossAxisAlignment:
                          CrossAxisAlignment.center,

                          children: [
                            _buildLogo(),

                            const SizedBox(height: 20),

                            Text(
                              'WaterBuddy.',

                              style: TextStyle(
                                fontSize: 30,
                                fontWeight:
                                FontWeight.w800,
                                letterSpacing: -1,

                                color:
                                AppTheme.primaryText(
                                  context,
                                ),
                              ),
                            ),

                            const SizedBox(height: 7),

                            Text(
                              'Daily hydration journal',

                              style: TextStyle(
                                fontSize: 13,

                                color:
                                AppTheme.secondaryText(
                                  context,
                                ),
                              ),
                            ),

                            const SizedBox(height: 25),

                            _buildLockIcon(context),

                            const SizedBox(height: 15),

                            Text(
                              'Welcome back!',

                              style: TextStyle(
                                fontSize: 25,
                                fontWeight:
                                FontWeight.bold,

                                color:
                                AppTheme.primaryText(
                                  context,
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              state.isBiometricEnabled
                                  ? 'Enter your PIN or use biometrics.'
                                  : 'Enter your four-digit security PIN.',

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                fontSize: 13,

                                color:
                                AppTheme.secondaryText(
                                  context,
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            _buildPinIndicators(
                              context,
                              state,
                            ),

                            const SizedBox(height: 15),

                            _buildStatusMessage(
                              context,
                              state,
                            ),

                            const SizedBox(height: 16),

                            _buildKeypad(
                              context,
                              state,
                            ),

                            // Biometric unlock button
                            if (state.isBiometricEnabled) ...[
                              const SizedBox(height: 20),

                              _buildBiometricButton(
                                context,
                                state,
                              ),
                            ],

                            const SizedBox(height: 22),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.center,

                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 17,

                                  color:
                                  AppTheme.accentColor(
                                    context,
                                  ),
                                ),

                                const SizedBox(width: 7),

                                Text(
                                  state.isBiometricEnabled
                                      ? 'Protected with PIN & Biometrics'
                                      : 'Protected with PIN',

                                  style: TextStyle(
                                    fontSize: 12,

                                    color:
                                    AppTheme.secondaryText(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // WATERBUDDY LOGO
  // ==========================================

  Widget _buildLogo() {
    return Container(
      width: 85,
      height: 85,

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            AppTheme.primary,
            AppTheme.secondary,
          ],
        ),

        borderRadius: BorderRadius.circular(26),

        boxShadow: const [
          BoxShadow(
            color: Color(0x400077B6),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),

      child: const Icon(
        Icons.water_drop_rounded,
        size: 48,
        color: Colors.white,
      ),
    );
  }

  // ==========================================
  // SECURITY LOCK ICON
  // ==========================================

  Widget _buildLockIcon(BuildContext context) {
    return Container(
      width: 55,
      height: 55,

      decoration: BoxDecoration(
        color: AppTheme.iconBackground(context),
        shape: BoxShape.circle,
      ),

      child: Icon(
        Icons.lock_outline_rounded,
        size: 28,

        color: AppTheme.accentColor(context),
      ),
    );
  }

  // ==========================================
  // PIN INDICATORS
  // ==========================================

  Widget _buildPinIndicators(
      BuildContext context,
      SecurityState state,
      ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: List.generate(
        4,
            (index) {
          final filled = index < _pin.length;

          return AnimatedContainer(
            duration:
            const Duration(milliseconds: 180),

            margin:
            const EdgeInsets.symmetric(
              horizontal: 10,
            ),

            width: 17,
            height: 17,

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              color: filled
                  ? AppTheme.accentColor(context)
                  : AppTheme.iconBackground(context),

              border: Border.all(
                width: 1.5,

                color: state.error != null
                    ? Theme.of(context)
                    .colorScheme.error
                    : AppTheme.accentColor(context),
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================
  // SECURITY STATUS MESSAGE
  // ==========================================

  Widget _buildStatusMessage(
      BuildContext context,
      SecurityState state,
      ) {
    if (state.isBiometricLoading) {
      return Column(
        children: [
          const SizedBox(
            width: 23,
            height: 23,

            child: CircularProgressIndicator(
              strokeWidth: 2.5,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Verifying biometrics...',

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 13,

              color:
              AppTheme.secondaryText(context),
            ),
          ),
        ],
      );
    }

    if (state.isLoading) {
      return const SizedBox(
        width: 22,
        height: 22,

        child: CircularProgressIndicator(
          strokeWidth: 2.5,
        ),
      );
    }

    if (state.lockoutRemaining > 0) {
      return Container(
        width: double.infinity,

        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme.errorContainer,

          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          children: [
            Text(
              'Too many incorrect attempts.',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontWeight: FontWeight.bold,

                color: Theme.of(context)
                    .colorScheme.onErrorContainer,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Try again in '
                  '${state.lockoutRemaining} seconds.',

              style: TextStyle(
                fontSize: 13,

                color: Theme.of(context)
                    .colorScheme.onErrorContainer,
              ),
            ),
          ],
        ),
      );
    }

    if (state.error != null) {
      return Column(
        children: [
          Text(
            state.error!,

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,

              color: Theme.of(context)
                  .colorScheme.error,
            ),
          ),

          const SizedBox(height: 5),

          if (state.failedAttempts > 0)
            Text(
              '${5 - state.failedAttempts} '
                  'PIN attempts remaining',

              style: TextStyle(
                fontSize: 12,

                color:
                AppTheme.secondaryText(context),
              ),
            ),
        ],
      );
    }

    return Text(
      'Enter PIN to unlock WaterBuddy',

      textAlign: TextAlign.center,

      style: TextStyle(
        fontSize: 12,

        color: AppTheme.secondaryText(context),
      ),
    );
  }

  // ==========================================
  // CUSTOM NUMERIC KEYPAD
  // ==========================================

  Widget _buildKeypad(
      BuildContext context,
      SecurityState state,
      ) {
    final disabled =
        state.isLoading ||
            state.isBiometricLoading ||
            state.lockoutRemaining > 0;

    const keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      '', '0', 'delete',
    ];

    return GridView.builder(
      shrinkWrap: true,

      physics:
      const NeverScrollableScrollPhysics(),

      padding: EdgeInsets.zero,

      itemCount: keys.length,

      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.65,
      ),

      itemBuilder: (context, index) {
        final key = keys[index];

        if (key.isEmpty) {
          return const SizedBox.shrink();
        }

        return _buildKey(
          context,
          key,
          disabled,
        );
      },
    );
  }

  // ==========================================
  // INDIVIDUAL KEYPAD BUTTON
  // ==========================================

  Widget _buildKey(
      BuildContext context,
      String key,
      bool disabled,
      ) {
    final isDelete = key == 'delete';

    return Opacity(
      opacity: disabled ? 0.45 : 1,

      child: Material(
        color: AppTheme.cardBackground(context),

        borderRadius: BorderRadius.circular(20),

        child: InkWell(
          borderRadius: BorderRadius.circular(20),

          onTap: disabled
              ? null
              : () {
            if (isDelete) {
              _deleteNumber();
            } else {
              _addNumber(key);
            }
          },

          child: Container(
            decoration: BoxDecoration(
              borderRadius:
              BorderRadius.circular(20),

              border: Border.all(
                color: AppTheme.borderColor(context),
              ),
            ),

            alignment: Alignment.center,

            child: isDelete
                ? Icon(
              Icons.backspace_outlined,

              size: 24,

              color:
              AppTheme.accentColor(context),
            )
                : Text(
              key,

              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w600,

                color:
                AppTheme.primaryText(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // BIOMETRIC UNLOCK BUTTON
  // ==========================================

  Widget _buildBiometricButton(
      BuildContext context,
      SecurityState state,
      ) {
    final disabled =
        state.isLoading ||
            state.isBiometricLoading ||
            state.lockoutRemaining > 0;

    return SizedBox(
      width: double.infinity,
      height: 55,

      child: OutlinedButton.icon(
        onPressed: disabled
            ? null
            : _unlockWithBiometric,

        icon: Icon(
          Icons.fingerprint_rounded,
          size: 29,

          color: disabled
              ? AppTheme.secondaryText(context)
              : AppTheme.accentColor(context),
        ),

        label: Text(
          state.isBiometricLoading
              ? 'Verifying...'
              : 'Unlock with Biometrics',

          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        style: OutlinedButton.styleFrom(
          foregroundColor:
          AppTheme.accentColor(context),

          backgroundColor:
          AppTheme.cardBackground(context),

          side: BorderSide(
            color: AppTheme.accentColor(context),
          ),

          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
