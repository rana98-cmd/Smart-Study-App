import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/notification_controller.dart';
import '../controllers/user_controller.dart';
import 'campus_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'statistics_screen.dart';

/// Login ke baad ki main screen. Role ke hisaab se alag:
/// - Student: Home, Campus, History, Stats (study tracker + campus)
/// - Teacher: sirf Campus (post, edit, delete). Teacher ko study tracker ki zaroorat nahi.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0; // student ka kaunsa tab khula hai
  late final UserController userC;

  // Internet na ho to role Firestore se nahi aata: 4 second baad student wali screen
  bool waitedForRole = false;
  Timer? roleTimer;

  static const List<Widget> studentPages = [
    HomeScreen(),
    CampusScreen(),
    HistoryScreen(),
    StatisticsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Login ke baad ek dafa: pehle user ka profile/role, phir notifications
    userC = Get.put(UserController());
    Get.put(NotificationController());

    roleTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => waitedForRole = true);
    });
  }

  @override
  void dispose() {
    roleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = userC.user.value;

      // Role abhi Firestore se aa raha hai: chhota sa loading
      if (profile == null && !waitedForRole) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      // TEACHER: sirf Campus
      if (userC.isTeacher) {
        return const CampusScreen();
      }

      // STUDENT: 4 tabs
      return Scaffold(
        // Tab badalne pe screen nayi banti hai, is liye data hamesha taaza hota hai
        body: studentPages[currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: currentIndex,
          onTap: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Campus'),
            BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
          ],
        ),
      );
    });
  }
}
