import 'dart:async';

import 'package:flutter/material.dart';

import '../models/session.dart';
import '../models/subject.dart';
import '../services/database_helper.dart';
import '../services/focus_guard_service.dart';
import '../utils/app_colors.dart';

class TimerScreen extends StatefulWidget {
  final Subject subject;

  const TimerScreen({super.key, required this.subject});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with WidgetsBindingObserver {
  static const int maxDistractions = 3; // 3 dafa app chhodi = session fail

  final List<int> minuteOptions = [1, 25, 50]; // 1 min demo ke liye
  int selectedMinutes = 25;
  late int remainingSeconds;
  Timer? timer;
  DateTime? endAt; // timer ghari ke hisaab se kab khatam hoga
  bool isRunning = false;
  bool hasStarted = false; // session ek dafa shuru ho chuka hai
  bool sessionOver = false; // session khatam ya fail ho chuka hai

  // Focus Guard
  bool focusGuardOn = true;
  int distractions = 0;
  DateTime? leftAt; // student ne kab app chhodi

  int get totalSeconds => selectedMinutes * 60;

  @override
  void initState() {
    super.initState();
    remainingSeconds = totalSeconds;
    WidgetsBinding.instance.addObserver(this); // app band/khuli ki khabar
    FocusGuardService.instance.start(onLeftApp); // Android ki "app chhodi" khabar
  }

  @override
  void dispose() {
    timer?.cancel(); // screen band ho to timer bhi band
    WidgetsBinding.instance.removeObserver(this);
    FocusGuardService.instance.stop();
    super.dispose();
  }

  // ---------------- FOCUS GUARD ----------------

  // Android ne bataya: student Home dabaa kar ya doosri app khol kar chala gaya
  void onLeftApp() {
    if (!focusGuardOn || !isRunning || sessionOver) return;
    leftAt = DateTime.now();
    distractions++;
    pauseTimer(); // bahar guzra waqt focus mein nahi ginega
  }

  // App wapas samne aayi
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && leftAt != null) {
      final awaySeconds = DateTime.now().difference(leftAt!).inSeconds;
      leftAt = null;

      if (distractions >= maxDistractions) {
        failSession();
      } else {
        showDistractionWarning(awaySeconds);
      }
    }
  }

  Future<void> showDistractionWarning(int awaySeconds) async {
    if (!mounted) return;
    final int chancesLeft = maxDistractions - distractions;

    final resume = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded,
            size: 48, color: Colors.orange),
        title: const Text('Distraction detected!'),
        content: Text(
          'You left the app for $awaySeconds '
          '${awaySeconds == 1 ? 'second' : 'seconds'}.\n'
          'The timer was paused.\n\n'
          'Distractions: $distractions / $maxDistractions\n'
          '$chancesLeft more and this session fails.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay paused'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Back to focus'),
          ),
        ],
      ),
    );

    if (resume == true && mounted) startTimer();
  }

  // 3 distractions: session fail, database mein save NAHI hota
  Future<void> failSession() async {
    timer?.cancel();
    endAt = null;
    if (!mounted) return;
    setState(() {
      sessionOver = true;
      isRunning = false;
    });

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.cancel, size: 48, color: Colors.red),
        title: const Text('Session failed'),
        content: const Text(
          'You left the app $maxDistractions times.\n'
          'This session was not saved. Try again and stay focused.',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, false);
  }

  // ---------------- TIMER ----------------

  void startTimer() {
    if (sessionOver) return;
    // Khatam hone ka waqt ghari se: phone ki screen band ho tab bhi sahi rehta hai
    endAt = DateTime.now().add(Duration(seconds: remainingSeconds));
    setState(() {
      isRunning = true;
      hasStarted = true;
    });
    timer?.cancel();
    // Har 1 second baad ye chalega
    timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  void tick() {
    if (endAt == null) return;
    final int msLeft = endAt!.difference(DateTime.now()).inMilliseconds;
    final int secondsLeft = (msLeft / 1000).ceil();

    if (secondsLeft <= 0) {
      timer?.cancel();
      endAt = null;
      setState(() {
        remainingSeconds = 0;
        isRunning = false;
        sessionOver = true;
      });
      finishSession();
    } else {
      setState(() => remainingSeconds = secondsLeft);
    }
  }

  void pauseTimer() {
    timer?.cancel();
    if (endAt != null) {
      final int msLeft = endAt!.difference(DateTime.now()).inMilliseconds;
      remainingSeconds = msLeft <= 0 ? 0 : (msLeft / 1000).ceil();
    }
    endAt = null;
    if (mounted) setState(() => isRunning = false);
  }

  void resetTimer() {
    timer?.cancel();
    endAt = null;
    setState(() {
      isRunning = false;
      hasStarted = false;
      distractions = 0;
      remainingSeconds = totalSeconds;
    });
  }

  void changeMinutes(int minutes) {
    setState(() {
      selectedMinutes = minutes;
      remainingSeconds = minutes * 60;
    });
  }

  // Timer poora: session database mein save (CREATE)
  Future<void> finishSession() async {
    final session = Session(
      subjectId: widget.subject.id!,
      minutes: selectedMinutes,
      date: DateTime.now().toIso8601String(),
      distractions: distractions,
    );
    await DatabaseHelper.insertSession(session);
    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.emoji_events, size: 48, color: Colors.amber),
        title: const Text('Well done!'),
        content: Text(
          '$selectedMinutes min of ${widget.subject.name} saved.\n'
          'Focus score: ${session.focusScore}% '
          '($distractions distractions)',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, true); // Detail screen ko batao ke session save hua
  }

  // Back button: chalta session chhodne se pehle poochho
  Future<bool> confirmLeave() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this session?'),
        content: const Text('Your progress will not be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    return result == true;
  }

  // 125 seconds → "02:05"
  String get timeText {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final double progress =
        totalSeconds == 0 ? 0 : remainingSeconds / totalSeconds;
    final Color color = widget.subject.color;

    return PopScope(
      canPop: !hasStarted || sessionOver,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final leave = await confirmLeave();
        if (leave && mounted) {
          timer?.cancel();
          Navigator.pop(context, false);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.subject.name)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text(
                'Focus Session',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Kitne minute: 1 / 25 / 50
              Wrap(
                spacing: 8,
                children: minuteOptions.map((minutes) {
                  return ChoiceChip(
                    label: Text('$minutes min'),
                    selected: selectedMinutes == minutes,
                    onSelected:
                        hasStarted ? null : (_) => changeMinutes(minutes),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              focusGuardCard(),
              const SizedBox(height: 32),

              // Gol progress circle aur beech mein waqt
              SizedBox(
                width: 250,
                height: 250,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      color: color,
                      backgroundColor: Colors.grey.shade200,
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            timeText,
                            style: const TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (hasStarted && !isRunning && !sessionOver)
                            Text(
                              'Paused',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (focusGuardOn) distractionMeter(),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: sessionOver
                        ? null
                        : (isRunning ? pauseTimer : startTimer),
                    icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
                    label: Text(
                      isRunning ? 'Pause' : (hasStarted ? 'Resume' : 'Start'),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(140, 50),
                    ),
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton.icon(
                    onPressed: sessionOver ? null : resetTimer,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(140, 50),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                focusGuardOn
                    ? 'Locking the screen is fine. Opening another app counts as a distraction.'
                    : 'Keep the app open while you study.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget focusGuardCard() {
    final bool supported = FocusGuardService.instance.isSupported;

    return Card(
      child: SwitchListTile(
        secondary: Icon(
          Icons.shield,
          color: focusGuardOn ? AppColors.primary : Colors.grey,
        ),
        title: const Text(
          'Focus Guard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          supported
              ? 'Leaving the app pauses the timer. $maxDistractions times = session failed.'
              : 'Works in the Android app only.',
        ),
        value: focusGuardOn,
        onChanged:
            hasStarted ? null : (value) => setState(() => focusGuardOn = value),
      ),
    );
  }

  // 3 gol nishan: har distraction pe ek bhar jata hai
  Widget distractionMeter() {
    final Color meterColor = distractions == 0
        ? Colors.green
        : (distractions == 1 ? Colors.orange : Colors.red);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < maxDistractions; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Icon(
              i < distractions ? Icons.circle : Icons.circle_outlined,
              size: 16,
              color: i < distractions ? meterColor : Colors.grey.shade400,
            ),
          ),
        const SizedBox(width: 8),
        Text(
          'Distractions: $distractions / $maxDistractions',
          style: TextStyle(fontWeight: FontWeight.bold, color: meterColor),
        ),
      ],
    );
  }
}
