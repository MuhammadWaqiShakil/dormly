import 'package:dormly/controller/owner/owner_dashboard_controller.dart';
import 'package:dormly/view/owner/owner_chat_screen.dart';
import 'package:dormly/view/owner/owner_dashboard.dart';
import 'package:dormly/view/owner/owner_profile_screen.dart';
import 'package:dormly/view/owner/owner_request_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OwnerBottomNav extends StatefulWidget {
  const OwnerBottomNav({super.key});

  @override
  State<OwnerBottomNav> createState() => _OwnerBottomNavState();
}

class _OwnerBottomNavState extends State<OwnerBottomNav> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // Put controller early so all tabs can find it
    Get.put(OwnerDashboardController());
    _pages = [
      const OwnerDashboardScreen(),
      const OwnerRequestScreen(),
      const OwnerChatScreen(),
      const OwnerProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF090E1D) : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF38BDF8),
          unselectedItemColor: const Color(0xFF64748B),
          selectedLabelStyle: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w400),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: "Dashboard"),
            BottomNavigationBarItem(icon: Icon(Icons.description_outlined), label: "Requests"),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline_rounded), label: "Chat"),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: "Profile"),
          ],
        ),
      ),
    );
  }
}

// Keep old name as alias for compatibility
class OwnerBottomNavScreen extends OwnerBottomNav {
  const OwnerBottomNavScreen({super.key});
}
