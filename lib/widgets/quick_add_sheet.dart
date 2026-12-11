
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/settings_cubit.dart';
import '../cubits/settings_state.dart';
import '../utils/app_theme.dart';

class QuickAddSheet extends StatefulWidget {
  const QuickAddSheet({super.key});

  // Open Quick Add Bottom Sheet
  static Future<void> show(BuildContext context) {
    final settingsCubit =
    context.read<SettingsCubit>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,

      builder: (context) {
        return BlocProvider.value(
          value: settingsCubit,
          child: const QuickAddSheet(),
        );
      },
    );
  }

  @override
  State<QuickAddSheet> createState() =>
      _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  final _formKey = GlobalKey<FormState>();

  late List<TextEditingController> _nameControllers;
  late List<TextEditingController> _amountControllers;

  bool _isSaving = false;

  String? _errorMessage;

  static const List<IconData> _icons = [
    Icons.local_drink_outlined,
    Icons.local_drink_rounded,
    Icons.water_drop_outlined,
  ];

  // ==========================================
  // LOAD CURRENT PRESETS
  // ==========================================

  @override
  void initState() {
    super.initState();

    final settings =
        context.read<SettingsCubit>().state;

    _nameControllers = List.generate(
      3,
          (index) => TextEditingController(
        text: settings.quickAddNames[index],
      ),
    );

    _amountControllers = List.generate(
      3,
          (index) => TextEditingController(
        text: settings.quickAddAmounts[index]
            .toString(),
      ),
    );
  }

  // ==========================================
  // DISPOSE CONTROLLERS
  // ==========================================

  @override
  void dispose() {
    for (final controller in _nameControllers) {
      controller.dispose();
    }

    for (final controller in _amountControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  // ==========================================
  // UPDATE LIVE PREVIEW
  // ==========================================

  void refreshPreview() {
    setState(() {
      _errorMessage = null;
    });
  }

  // ==========================================
  // RESET TO DEFAULT
  // ==========================================

  void resetToDefault() {
    if (_isSaving) return;

    setState(() {
      for (int i = 0; i < 3; i++) {
        _nameControllers[i].text =
        SettingsState.defaultQuickAddNames[i];

        _amountControllers[i].text =
            SettingsState.defaultQuickAddAmounts[i]
                .toString();
      }

      _errorMessage = null;
    });

    _formKey.currentState?.validate();
  }

  // ==========================================
  // SAVE CUSTOM PRESETS
  // ==========================================

  Future<void> saveChanges() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final settingsCubit =
    context.read<SettingsCubit>();

    final names = _nameControllers
        .map((controller) => controller.text.trim())
        .toList();

    final amounts = _amountControllers
        .map((controller) =>
        int.parse(controller.text.trim()))
        .toList();

    final success =
    await settingsCubit.updateQuickAddPresets(
      names: names,
      amounts: amounts,
    );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _errorMessage =
            settingsCubit.state.error ??
                'Unable to save preferences. Try again.';
      });
    }
  }

  // ==========================================
  // MAIN BOTTOM SHEET
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final keyboardHeight =
        MediaQuery.viewInsetsOf(context).bottom;

    return PopScope(
      canPop: !_isSaving,

      child: Padding(
        padding: EdgeInsets.only(
          bottom: keyboardHeight,
        ),

        child: Container(
          constraints: BoxConstraints(
            maxHeight:
            MediaQuery.sizeOf(context).height *
                0.88,
          ),

          decoration: BoxDecoration(
            color: AppTheme.pageBackground(context),

            borderRadius:
            const BorderRadius.vertical(
              top: Radius.circular(32),
            ),
          ),

          child: SafeArea(
            top: false,

            child: SingleChildScrollView(
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior
                  .onDrag,

              padding: const EdgeInsets.fromLTRB(
                20, 12, 20, 24,
              ),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  mainAxisSize: MainAxisSize.min,

                  children: [
                    buildDragHandle(context),

                    const SizedBox(height: 18),

                    buildTitle(context),

                    const SizedBox(height: 18),

                    buildHeader(),

                    const SizedBox(height: 24),

                    Text(
                      'Your Quick Add Presets',

                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color:
                        AppTheme.primaryText(context),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Personalise the names and amounts '
                          'of your three shortcuts.',

                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color:
                        AppTheme.secondaryText(context),
                      ),
                    ),

                    const SizedBox(height: 16),

                    ...List.generate(
                      3,
                          (index) =>
                          buildPresetCard(context, index),
                    ),

                    const SizedBox(height: 10),

                    buildLivePreview(context),

                    const SizedBox(height: 24),

                    if (_errorMessage != null) ...[
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context)
                              .colorScheme.error,
                        ),
                      ),

                      const SizedBox(height: 12),
                    ],

                    buildSaveButton(),

                    const SizedBox(height: 12),

                    buildResetButton(context),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // DRAG HANDLE
  // ==========================================

  Widget buildDragHandle(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 5,

        decoration: BoxDecoration(
          color: AppTheme.secondaryText(context)
              .withValues(alpha: 0.35),

          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  // ==========================================
  // TITLE
  // ==========================================

  Widget buildTitle(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Customise Quick Add',

            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,

              color: AppTheme.primaryText(context),
            ),
          ),
        ),

        IconButton(
          tooltip: 'Close',

          onPressed: _isSaving
              ? null
              : () => Navigator.of(context).pop(),

          icon: Icon(
            Icons.close_rounded,
            color: AppTheme.secondaryText(context),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // OCEAN GLASS HEADER
  // ==========================================

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            Color(0xFF123B63),
            Color(0xFF075B89),
            Color(0xFF0077B6),
          ],
        ),

        borderRadius: BorderRadius.circular(25),

        boxShadow: const [
          BoxShadow(
            color: Color(0x250077B6),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),

      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  'MAKE IT YOURS',

                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.iceBlue,
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  'Your Cup.\nYour Choice.',

                  style: TextStyle(
                    fontSize: 26,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  'Create shortcuts for your favourite '
                      'cups and bottles.',

                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppTheme.iceBlue,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Container(
            width: 85,
            height: 100,

            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.10,
              ),

              borderRadius:
              BorderRadius.circular(22),

              border: Border.all(
                color: Colors.white.withValues(
                  alpha: 0.25,
                ),
              ),
            ),

            child: const Stack(
              alignment: Alignment.center,

              children: [
                Positioned(
                  left: 8,
                  bottom: 20,

                  child: Icon(
                    Icons.local_drink_outlined,
                    size: 39,
                    color: Color(0xFF90E0EF),
                  ),
                ),

                Positioned(
                  right: 7,
                  top: 15,

                  child: Icon(
                    Icons.water_drop_rounded,
                    size: 43,
                    color: Color(0xFFCAF0F8),
                  ),
                ),

                Positioned(
                  bottom: 12,
                  right: 9,

                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 16,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PRESET EDITOR CARD
  // ==========================================

  Widget buildPresetCard(
      BuildContext context,
      int index,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),

        borderRadius: BorderRadius.circular(22),

        border: Border.all(
          color: AppTheme.borderColor(context),
        ),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,

                decoration: BoxDecoration(
                  color:
                  AppTheme.iconBackground(context),

                  borderRadius:
                  BorderRadius.circular(13),
                ),

                child: Icon(
                  _icons[index],
                  size: 23,
                  color:
                  AppTheme.accentColor(context),
                ),
              ),

              const SizedBox(width: 12),

              Text(
                'Preset ${index + 1}',

                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,

                  color:
                  AppTheme.primaryText(context),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _nameControllers[index],

            enabled: !_isSaving,

            inputFormatters: [
              LengthLimitingTextInputFormatter(20),
            ],

            onChanged: (_) => refreshPreview(),

            textInputAction: TextInputAction.next,

            style: TextStyle(
              color: AppTheme.primaryText(context),
              fontSize: 14,
            ),

            decoration: buildInputDecoration(
              context,
              label: 'Display name',
              icon: Icons.edit_outlined,
            ),

            validator: (value) {
              final name = value?.trim() ?? '';

              if (name.isEmpty) {
                return 'Enter a display name.';
              }

              if (name.length > 20) {
                return 'Maximum 20 characters.';
              }

              return null;
            },
          ),

          const SizedBox(height: 14),

          TextFormField(
            controller: _amountControllers[index],

            enabled: !_isSaving,

            keyboardType: TextInputType.number,

            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],

            onChanged: (_) => refreshPreview(),

            style: TextStyle(
              color: AppTheme.primaryText(context),
              fontSize: 14,
            ),

            decoration: buildInputDecoration(
              context,
              label: 'Amount',
              icon: Icons.water_drop_outlined,
              suffix: 'ml',
            ),

            validator: (value) {
              final amount = int.tryParse(
                value?.trim() ?? '',
              );

              if (amount == null || amount <= 0) {
                return 'Enter a valid amount.';
              }

              if (amount > 5000) {
                return 'Maximum input is 5000 ml.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // INPUT DECORATION
  // ==========================================

  InputDecoration buildInputDecoration(
      BuildContext context, {
        required String label,
        required IconData icon,
        String? suffix,
      }) {
    return InputDecoration(
      labelText: label,
      suffixText: suffix,

      labelStyle: TextStyle(
        color: AppTheme.secondaryText(context),
        fontSize: 13,
      ),

      prefixIcon: Icon(
        icon,
        size: 20,
        color: AppTheme.accentColor(context),
      ),

      filled: true,

      fillColor: AppTheme.pageBackground(context),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),

        borderSide: BorderSide(
          color: AppTheme.borderColor(context),
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),

        borderSide: BorderSide(
          color: AppTheme.accentColor(context),
          width: 1.5,
        ),
      ),
    );
  }

  // ==========================================
  // LIVE QUICK ADD PREVIEW
  // ==========================================

  Widget buildLivePreview(BuildContext context) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Icon(
              Icons.visibility_outlined,
              size: 21,
              color: AppTheme.accentColor(context),
            ),

            const SizedBox(width: 8),

            Text(
              'Live Preview',

              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryText(context),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Text(
          'This is how your Quick Add buttons '
              'will appear on the Home screen.',

          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: AppTheme.secondaryText(context),
          ),
        ),

        const SizedBox(height: 14),

        Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: List.generate(
            3,
                (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == 2 ? 0 : 8,
                  ),

                  child: buildPreviewCard(
                    context,
                    index,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildPreviewCard(
      BuildContext context,
      int index,
      ) {
    final name =
    _nameControllers[index].text.trim();

    final amount = int.tryParse(
      _amountControllers[index].text.trim(),
    );

    final validAmount = amount != null &&
        amount > 0 &&
        amount <= 5000;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 16,
      ),

      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),

        borderRadius: BorderRadius.circular(20),

        border: Border.all(
          color: AppTheme.borderColor(context),
        ),
      ),

      child: Column(
        children: [
          Icon(
            _icons[index],
            size: 28,
            color: AppTheme.accentColor(context),
          ),

          const SizedBox(height: 12),

          FittedBox(
            fit: BoxFit.scaleDown,

            child: Text(
              validAmount ? '$amount ml' : '-- ml',

              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,

                color:
                AppTheme.primaryText(context),
              ),
            ),
          ),

          const SizedBox(height: 7),

          SizedBox(
            height: 32,

            child: Text(
              name.isEmpty ? 'Preset' : name,

              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 11,
                color:
                AppTheme.secondaryText(context),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Container(
            width: 32,
            height: 32,

            decoration: BoxDecoration(
              color:
              AppTheme.iconBackground(context),
              shape: BoxShape.circle,
            ),

            child: Icon(
              Icons.add_rounded,
              color: AppTheme.accentColor(context),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SAVE BUTTON
  // ==========================================

  Widget buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,

      child: ElevatedButton(
        onPressed: _isSaving ? null : saveChanges,

        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),

        child: _isSaving
            ? const SizedBox(
          width: 22,
          height: 22,

          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        )
            : const Row(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [
            Icon(Icons.check_rounded),

            SizedBox(width: 8),

            Text(
              'Save Changes',

              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // RESET BUTTON
  // ==========================================

  Widget buildResetButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,

      child: OutlinedButton.icon(
        onPressed:
        _isSaving ? null : resetToDefault,

        icon: const Icon(
          Icons.restart_alt_rounded,
        ),

        label: const Text('Reset to Default'),

        style: OutlinedButton.styleFrom(
          foregroundColor:
          AppTheme.accentColor(context),

          side: BorderSide(
            color: AppTheme.borderColor(context),
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ),
    );
  }
}
