
import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';

  // ==========================================
  // FAQ DATA
  // ==========================================

  static const List<_FaqCategory> _categories = [
    _FaqCategory(
      title: 'Getting Started',
      icon: Icons.water_drop_rounded,
      questions: [
        _FaqItem(
          question: 'How do I add a water record?',
          answer:
          'Open the Home screen and select your '
              'preferred amount using the Quick Add '
              'buttons. Your record will be saved '
              'automatically.',
        ),
        _FaqItem(
          question: 'How do I enter a custom amount?',
          answer:
          'Select the custom amount option on '
              'the Home screen. Enter your desired '
              'amount in millilitres (ml) and '
              'confirm to save the record.',
        ),
        _FaqItem(
          question: 'What does the water bottle display?',
          answer:
          'The animated water bottle provides '
              'a visual representation of your '
              'recorded daily water intake.',
        ),
      ],
    ),

    _FaqCategory(
      title: 'History & Statistics',
      icon: Icons.bar_chart_rounded,
      questions: [
        _FaqItem(
          question: 'How do I view my previous records?',
          answer:
          'Open the History screen and tap the '
              'date selector. Choose a date to view '
              'your recorded water intake for that day.',
        ),
        _FaqItem(
          question: 'How do I edit a water record?',
          answer:
          'Open History and locate the record '
              'you want to update. Tap the three-dot '
              'menu, select Edit Record, enter the '
              'new amount and save your changes.',
        ),
        _FaqItem(
          question: 'How do I delete a water record?',
          answer:
          'Tap the three-dot menu beside the '
              'record you want to remove. Select '
              'Delete Record and confirm your action.',
        ),
        _FaqItem(
          question: 'How do I view weekly or monthly statistics?',
          answer:
          'Open History and navigate to Your '
              'Insights. Select Weekly or Monthly '
              'to explore your records for the '
              'selected period.',
        ),
        _FaqItem(
          question: 'What does Recorded Days mean?',
          answer:
          'Recorded Days indicates the number '
              'of different days with at least one '
              'water intake record within the '
              'selected period.',
        ),
      ],
    ),

    _FaqCategory(
      title: 'Reminders',
      icon: Icons.notifications_active_rounded,
      questions: [
        _FaqItem(
          question: 'How do I set a daily reminder?',
          answer:
          'Open the Reminders screen and '
              'configure your preferred notification '
              'time. Make sure your reminder is enabled.',
        ),
        _FaqItem(
          question: 'Why am I not receiving notifications?',
          answer:
          'Check whether notification permissions '
              'are enabled in your Android settings. '
              'Ensure your reminder is active and '
              'the selected time is correct. '
              'Device battery restrictions may also '
              'affect scheduled notifications.',
        ),
        _FaqItem(
          question: 'Can I use reminders without internet?',
          answer:
          'Yes. WaterBuddy uses local '
              'notifications, so reminders do not '
              'require an internet connection.',
        ),
      ],
    ),

    _FaqCategory(
      title: 'Personalisation',
      icon: Icons.palette_rounded,
      questions: [
        _FaqItem(
          question: 'How do I enable Dark Mode?',
          answer:
          'Open Settings and locate the '
              'Appearance section. Enable Dark Mode '
              'to switch to the Midnight Ocean theme.',
        ),
        _FaqItem(
          question: 'How do I change my display name?',
          answer:
          'Open Settings and tap the edit icon '
              'on your profile card. Enter your '
              'preferred display name and tap Save.',
        ),
        _FaqItem(
          question: 'Can I disable the water animation?',
          answer:
          'Yes. Open Settings and locate '
              'Personal Preferences. Turn off '
              'Water Animation to disable the '
              'animated water bottle.',
        ),
        _FaqItem(
          question: 'Can I view the app introduction again?',
          answer:
          'Yes. Open Settings and locate the '
              'Application section. Select View App '
              'Introduction to explore the onboarding '
              'pages again.',
        ),
      ],
    ),

    _FaqCategory(
      title: 'Security & Data Storage',
      icon: Icons.shield_outlined,
      questions: [
        _FaqItem(
          question: 'How do I enable PIN Lock?',
          answer:
          'Open Settings and navigate to Security. '
              'Enable PIN Lock, create a four-digit '
              'PIN and confirm it. This feature is '
              'optional.',
        ),
        _FaqItem(
          question: 'How do I enable Biometric Unlock?',
          answer:
          'Enable PIN Lock first. Your device '
              'must support biometric authentication '
              'and have registered biometrics. '
              'Enable Biometric Unlock in Settings '
              'and follow the verification instructions.',
        ),
        _FaqItem(
          question: 'What happens if I forget my PIN?',
          answer:
          'WaterBuddy does not provide online '
              'PIN recovery. Remember your security '
              'PIN before enabling application protection.',
        ),
        _FaqItem(
          question: 'Where are my water records stored?',
          answer:
          'Your water records are stored locally '
              'on your device using SQLite. Personal '
              'preferences are saved using '
              'SharedPreferences.',
        ),
        _FaqItem(
          question: 'Will resetting preferences delete my records?',
          answer:
          'Reset Preferences is designed to restore '
              'personal application settings without '
              'deleting your water records or '
              'security information.',
        ),
        _FaqItem(
          question: 'Does WaterBuddy require internet access?',
          answer:
          'The main features of WaterBuddy, '
              'including water recording, history, '
              'statistics and local reminders, '
              'can be used offline.',
        ),
      ],
    ),
  ];

  // SEARCH FILTER

  List<_FaqCategory> get filteredCategories {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _categories;
    }

    return _categories.map((category) {
      final matchingQuestions =
      category.questions.where((item) {
        return item.question.toLowerCase().contains(query) ||
            item.answer.toLowerCase().contains(query) ||
            category.title.toLowerCase().contains(query);
      }).toList();

      return _FaqCategory(
        title: category.title,
        icon: category.icon,
        questions: matchingQuestions,
      );
    }).where((category) {
      return category.questions.isNotEmpty;
    }).toList();
  }

  int get totalResults {
    return filteredCategories.fold<int>(
      0,
          (total, category) =>
      total + category.questions.length,
    );
  }

  // DISPOSE

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // MAIN FAQ SCREEN

  @override
  Widget build(BuildContext context) {
    final categories = filteredCategories;

    return Scaffold(
      backgroundColor:
      AppTheme.pageBackground(context),

      appBar: AppBar(
        backgroundColor:
        AppTheme.pageBackground(context),

        foregroundColor:
        AppTheme.primaryText(context),

        elevation: 0,
        scrolledUnderElevation: 0,

        title: const Text(
          'Help & Support',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,

          padding: const EdgeInsets.fromLTRB(
            20, 10, 20, 25,
          ),

          children: [
            buildHeader(context),

            const SizedBox(height: 25),

            buildSearchBar(context),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: Text(
                    _searchQuery.trim().isEmpty
                        ? 'Frequently Asked Questions'
                        : 'Search Results',

                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color:
                      AppTheme.primaryText(context),
                    ),
                  ),
                ),

                Text(
                  '$totalResults questions',

                  style: TextStyle(
                    fontSize: 12,
                    color:
                    AppTheme.secondaryText(context),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            if (categories.isEmpty)
              buildEmptyState(context)
            else
              ...categories.map(
                    (category) =>
                    buildCategory(context, category),
              ),
          ],
        ),
      ),
    );
  }

  // GLASS-STYLE HEADER

  Widget buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),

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

        borderRadius: BorderRadius.circular(28),

        boxShadow: const [
          BoxShadow(
            color: Color(0x350077B6),
            blurRadius: 24,
            offset: Offset(0, 10),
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
                  'WATERBUDDY GUIDE',

                  style: TextStyle(
                    color: Color(0xFF90E0EF),
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 13),

                Text(
                  'How can\nwe help?',

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    height: 1.1,
                    letterSpacing: -0.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                SizedBox(height: 12),

                Text(
                  'Everything you need to know '
                      'about WaterBuddy.',

                  style: TextStyle(
                    color: Color(0xFFCAF0F8),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          buildIllustration(),
        ],
      ),
    );
  }

  // CUSTOM HELP BOOK ILLUSTRATION

  Widget buildIllustration() {
    return SizedBox(
      width: 105,
      height: 130,

      child: Stack(
        alignment: Alignment.center,

        children: [
          Container(
            width: 100,
            height: 100,

            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(
                alpha: 0.08,
              ),
            ),
          ),

          Transform.rotate(
            angle: 0.15,

            child: Container(
              width: 65,
              height: 86,

              decoration: BoxDecoration(
                color: const Color(0xFF48CAE4)
                    .withValues(alpha: 0.30),

                borderRadius:
                BorderRadius.circular(14),

                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: 0.35,
                  ),
                ),
              ),
            ),
          ),

          Transform.translate(
            offset: const Offset(-5, -4),

            child: Transform.rotate(
              angle: -0.12,

              child: Container(
                width: 66,
                height: 88,

                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,

                    colors: [
                      Color(0xFF39789D),
                      Color(0xFF123B63),
                    ],
                  ),

                  borderRadius:
                  BorderRadius.circular(14),

                  border: Border.all(
                    color: const Color(0xFF90E0EF),
                    width: 1.2,
                  ),

                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x35000000),
                      blurRadius: 15,
                      offset: Offset(0, 7),
                    ),
                  ],
                ),

                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,

                  children: [
                    const Text(
                      '?',

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 37,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    Container(
                      width: 29,
                      height: 3,

                      decoration: BoxDecoration(
                        color: const Color(0xFF90E0EF),
                        borderRadius:
                        BorderRadius.circular(4),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Container(
                      width: 20,
                      height: 3,

                      decoration: BoxDecoration(
                        color: const Color(0xFF90E0EF),
                        borderRadius:
                        BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: 8,
            right: 5,

            child: buildBubble(16),
          ),

          Positioned(
            bottom: 10,
            left: 2,

            child: buildBubble(12),
          ),

          Positioned(
            bottom: 6,
            right: 12,

            child: buildBubble(8),
          ),
        ],
      ),
    );
  }

  Widget buildBubble(double size) {
    return Container(
      width: size,
      height: size,

      decoration: BoxDecoration(
        shape: BoxShape.circle,

        color: Colors.white.withValues(
          alpha: 0.10,
        ),

        border: Border.all(
          color: const Color(0xFF90E0EF)
              .withValues(alpha: 0.60),
        ),
      ),

      alignment: Alignment.topLeft,

      child: Padding(
        padding: EdgeInsets.all(size * 0.20),

        child: Container(
          width: size * 0.20,
          height: size * 0.20,

          decoration: const BoxDecoration(
            color: Colors.white70,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  // SEARCH BAR

  Widget buildSearchBar(BuildContext context) {
    return TextField(
      controller: _searchController,

      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },

      style: TextStyle(
        color: AppTheme.primaryText(context),
        fontSize: 14,
      ),

      decoration: InputDecoration(
        hintText: 'Search for a question...',

        hintStyle: TextStyle(
          color: AppTheme.secondaryText(context),
          fontSize: 13,
        ),

        filled: true,

        fillColor:
        AppTheme.cardBackground(context),

        prefixIcon: Icon(
          Icons.search_rounded,
          color: AppTheme.accentColor(context),
        ),

        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
          tooltip: 'Clear search',

          icon: Icon(
            Icons.close_rounded,
            color:
            AppTheme.secondaryText(context),
          ),

          onPressed: () {
            _searchController.clear();

            setState(() {
              _searchQuery = '';
            });
          },
        )
            : null,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),

          borderSide: BorderSide(
            color: AppTheme.borderColor(context),
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),

          borderSide: BorderSide(
            color: AppTheme.accentColor(context),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // FAQ CATEGORY

  Widget buildCategory(
      BuildContext context,
      _FaqCategory category,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,

                decoration: BoxDecoration(
                  color:
                  AppTheme.iconBackground(context),

                  borderRadius:
                  BorderRadius.circular(12),
                ),

                child: Icon(
                  category.icon,
                  size: 21,
                  color:
                  AppTheme.accentColor(context),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  category.title,

                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color:
                    AppTheme.primaryText(context),
                  ),
                ),
              ),

              Text(
                '${category.questions.length}',

                style: TextStyle(
                  fontSize: 12,
                  color:
                  AppTheme.secondaryText(context),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          ...category.questions.map(
                (item) => buildQuestionCard(
              context,
              item,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EXPANDABLE QUESTION CARD
  // ==========================================

  Widget buildQuestionCard(
      BuildContext context,
      _FaqItem item,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),

      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),

        borderRadius: BorderRadius.circular(19),

        border: Border.all(
          color: AppTheme.borderColor(context),
        ),
      ),

      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),

        child: ExpansionTile(
          key: PageStorageKey(item.question),

          tilePadding:
          const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 5,
          ),

          childrenPadding:
          const EdgeInsets.fromLTRB(
            16, 0, 16, 18,
          ),

          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(19),
          ),

          collapsedShape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(19),
          ),

          iconColor:
          AppTheme.accentColor(context),

          collapsedIconColor:
          AppTheme.accentColor(context),

          title: Text(
            item.question,

            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w600,

              color:
              AppTheme.primaryText(context),
            ),
          ),

          children: [
            Divider(
              color:
              AppTheme.borderColor(context),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,

              child: Text(
                item.answer,

                style: TextStyle(
                  fontSize: 13,
                  height: 1.7,

                  color:
                  AppTheme.secondaryText(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // EMPTY SEARCH STATE

  Widget buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),

        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              color:
              AppTheme.iconBackground(context),
            ),

            child: Icon(
              Icons.search_off_rounded,
              size: 42,

              color:
              AppTheme.accentColor(context),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'No questions found',

            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,

              color:
              AppTheme.primaryText(context),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Try searching with another keyword.',
            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 13,
              color:
              AppTheme.secondaryText(context),
            ),
          ),

          const SizedBox(height: 18),

          OutlinedButton(
            onPressed: () {
              _searchController.clear();

              setState(() {
                _searchQuery = '';
              });
            },

            child: const Text('Clear Search'),
          ),
        ],
      ),
    );
  }
}

// FAQ DATA MODELS

class _FaqCategory {
  final String title;
  final IconData icon;
  final List<_FaqItem> questions;

  const _FaqCategory({
    required this.title,
    required this.icon,
    required this.questions,
  });
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({
    required this.question,
    required this.answer,
  });
}
