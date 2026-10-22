import 'package:flutter/material.dart';

void main() => runApp(const AgeCalculatorApp());

const Color kBackground = Color(0xFF05130E);
const Color kBackgroundTop = Color(0xFF0B2A1D);
const Color kCard = Color(0xFF102E22);
const Color kPaper = Color(0xFFF7FCF8);
const Color kInk = Color(0xFF0B3B2A);
const Color kGreen = Color(0xFF22C55E);
const Color kMint = Color(0xFF34D399);
const Color kMuted = Color(0xFF87A99C);

const List<String> kMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const List<String> kWeekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

String longDate(DateTime date) =>
    '${date.day} ${kMonths[date.month - 1]} ${date.year}';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class AgeResult {
  const AgeResult({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
  });

  final int years;
  final int months;
  final int days;
  final int totalDays;
}

AgeResult computeAge(DateTime birth, DateTime today) {
  final b = dateOnly(birth);
  final t = dateOnly(today);

  var years = t.year - b.year;
  var anniversary = DateTime(b.year + years, b.month, b.day);
  if (anniversary.isAfter(t)) {
    years--;
    anniversary = DateTime(b.year + years, b.month, b.day);
  }

  var months = 0;
  var cursor = anniversary;
  while (true) {
    final year = cursor.year;
    final month = cursor.month + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    final day = cursor.day > lastDay ? lastDay : cursor.day;
    final next = DateTime(year, month, day);
    if (next.isAfter(t)) break;
    cursor = next;
    months++;
  }

  return AgeResult(
    years: years,
    months: months,
    days: t.difference(cursor).inDays,
    totalDays: t.difference(b).inDays,
  );
}

int daysUntilNextBirthday(DateTime birth, DateTime today) {
  final t = dateOnly(today);
  var next = DateTime(t.year, birth.month, birth.day);
  if (next.isBefore(t)) {
    next = DateTime(t.year + 1, birth.month, birth.day);
  }
  return next.difference(t).inDays;
}

class AgeCalculatorApp extends StatelessWidget {
  const AgeCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ColorScheme.fromSeed(
      seedColor: kMint,
      brightness: Brightness.dark,
    );
    return MaterialApp(
      title: 'Age Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: base.copyWith(
          primary: kMint,
          surface: kBackground,
          onSurface: Colors.white,
        ),
        scaffoldBackgroundColor: kBackground,
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Color(0xFF1B3E32),
          contentTextStyle: TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: const AgeScreen(),
    );
  }
}

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen> {
  DateTime? _birthDate;

  Future<void> _pickDate() async {
    final now = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
      helpText: 'Select your birth date',
    );
    if (picked == null) return;
    setState(() => _birthDate = dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) {
    final birth = _birthDate;
    final today = DateTime.now();
    final result = birth == null ? null : computeAge(birth, today);
    final untilBirthday = birth == null ? 0 : daysUntilNextBirthday(birth, today);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kBackgroundTop, kBackground],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: kGreen,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: kGreen.withValues(alpha: 0.3),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.cake_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Age Calculator',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Your exact age in years, months and days',
                          style: TextStyle(fontSize: 12.5, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _DateCard(
                birth: birth,
                onPick: _pickDate,
              ),
              const SizedBox(height: 16),
              if (result == null)
                const _PromptCard()
              else ...[
                _ResultCard(
                  years: result.years,
                  months: result.months,
                  days: result.days,
                  dayBorn: kWeekdays[birth!.weekday - 1],
                  daysToBirthday: untilBirthday,
                ),
                const SizedBox(height: 16),
                _StatsGrid(
                  totalDays: result.totalDays,
                  totalMonths: result.years * 12 + result.months,
                  totalWeeks: result.totalDays ~/ 7,
                  totalHours: result.totalDays * 24,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({required this.birth, required this.onPick});

  final DateTime? birth;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCard,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPick,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: kMint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: kMint,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      birth == null ? 'Select your birth date' : 'Born on',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      birth == null ? 'Tap to choose a date' : longDate(birth!),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                birth == null ? 'Choose' : 'Change',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: kMint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromptCard extends StatelessWidget {
  const _PromptCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: kMint.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_available_rounded,
              size: 34,
              color: kMint,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Know your exact age',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pick your birth date and see your age\nin years, months and days.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: kMuted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.years,
    required this.months,
    required this.days,
    required this.dayBorn,
    required this.daysToBirthday,
  });

  final int years;
  final int months;
  final int days;
  final String dayBorn;
  final int daysToBirthday;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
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
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: kGreen,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$years ${years == 1 ? 'Year' : 'Years'}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                        letterSpacing: -1,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$months ${months == 1 ? 'Month' : 'Months'} $days ${days == 1 ? 'Day' : 'Days'}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3B6B57),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(height: 1, color: kInk.withValues(alpha: 0.08)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Born on a',
                  value: dayBorn,
                  color: kGreen,
                ),
              ),
              Container(
                width: 1,
                height: 34,
                color: kInk.withValues(alpha: 0.08),
              ),
              Expanded(
                child: _MiniStat(
                  label: 'Next birthday',
                  value: daysToBirthday == 0
                      ? 'Today'
                      : 'in $daysToBirthday ${daysToBirthday == 1 ? 'day' : 'days'}',
                  color: kGreen,
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: Color(0xFF7C9B8C)),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.totalDays,
    required this.totalMonths,
    required this.totalWeeks,
    required this.totalHours,
  });

  final int totalDays;
  final int totalMonths;
  final int totalWeeks;
  final int totalHours;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.today_rounded,
                label: 'Total days',
                value: '$totalDays',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.calendar_view_month_rounded,
                label: 'Total months',
                value: '$totalMonths',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.date_range_rounded,
                label: 'Total weeks',
                value: '$totalWeeks',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.schedule_rounded,
                label: 'Hours lived',
                value: '$totalHours',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: kMint),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: kMuted),
          ),
        ],
      ),
    );
  }
}
