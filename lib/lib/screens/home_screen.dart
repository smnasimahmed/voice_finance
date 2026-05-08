import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../controllers/voice_controller.dart';
import 'expense_screen.dart';
import 'borrow_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (home) => GetBuilder<VoiceController>(
        builder: (voice) => Scaffold(
          appBar: AppBar(
            title: Text(
              home.currentIndex == 0 ? '💸 Expense' : '🤝 Borrow',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: home.currentIndex == 0
                ? Colors.red.shade600
                : Colors.orange.shade700,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: Column(
            children: [
              _VoiceStatusBar(voice: voice),
              Expanded(
                child: IndexedStack(
                  index: home.currentIndex,
                  children: const [ExpenseScreen(), BorrowScreen()],
                ),
              ),
            ],
          ),
          floatingActionButton: _MicButton(voice: voice),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: _BottomBar(home: home),
        ),
      ),
    );
  }
}

// ── Voice Status Bar ──
class _VoiceStatusBar extends StatelessWidget {
  final VoiceController voice;
  const _VoiceStatusBar({required this.voice});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: voice.isListening ? Colors.deepPurple.shade300 : Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.record_voice_over,
            size: 16,
            color: voice.isListening ? Colors.deepPurple : Colors.grey,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              voice.liveText.isNotEmpty ? '"${voice.liveText}"' : voice.statusMsg,
              style: TextStyle(
                fontSize: 13,
                fontStyle: voice.liveText.isNotEmpty ? FontStyle.italic : FontStyle.normal,
                color: voice.isListening ? Colors.deepPurple : Colors.grey.shade600,
              ),
            ),
          ),
          if (voice.lastCategory != null) _CategoryBadge(category: voice.lastCategory!),
        ],
      ),
    );
  }
}

// ── Category Badge ──
class _CategoryBadge extends StatelessWidget {
  final String category;
  const _CategoryBadge({required this.category});

  @override
  Widget build(BuildContext context) {
    final label = switch (category) {
      'both'    => '💸 + 🤝',
      'borrow'  => '🤝 Borrow',
      _         => '💸 Expense',
    };
    final color = switch (category) {
      'both'   => Colors.purple.shade50,
      'borrow' => Colors.orange.shade50,
      _        => Colors.red.shade50,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

// ── Mic FAB ──
class _MicButton extends StatelessWidget {
  final VoiceController voice;
  const _MicButton({required this.voice});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => voice.startListening(),
      onTapUp: (_) => voice.stopListening(),
      onTapCancel: () => voice.stopListening(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: voice.isListening ? 72 : 58,
        height: voice.isListening ? 72 : 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: voice.isListening
              ? Colors.deepPurple.shade400
              : Colors.deepPurple.shade700,
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.4),
              blurRadius: voice.isListening ? 20 : 8,
              spreadRadius: voice.isListening ? 4 : 0,
            ),
          ],
        ),
        child: Icon(
          voice.isListening ? Icons.stop : Icons.mic,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}

// ── Bottom Bar ──
class _BottomBar extends StatelessWidget {
  final HomeController home;
  const _BottomBar({required this.home});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.money_off,
            label: 'Expense',
            selected: home.currentIndex == 0,
            color: Colors.red.shade600,
            onTap: () => home.changeTab(0),
          ),
          const SizedBox(width: 48), // space for FAB notch
          _NavItem(
            icon: Icons.handshake_outlined,
            label: 'Borrow',
            selected: home.currentIndex == 1,
            color: Colors.orange.shade700,
            onTap: () => home.changeTab(1),
          ),
        ],
      ),
    );
  }
}

// ── Nav Item ──
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: selected ? color : Colors.grey),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: selected ? color : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}