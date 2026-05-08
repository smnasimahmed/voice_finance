import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/borrow_controller.dart';

class BorrowScreen extends StatelessWidget {
  const BorrowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BorrowController>(
      builder: (ctrl) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: Column(
            children: [
              // ── Total Card ──
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orange.shade700,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('Total Borrow',
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Text('৳ ${ctrl.totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

              // ── Voice Status Box ──
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: ctrl.isListening
                        ? Colors.orange.shade400
                        : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.record_voice_over,
                            size: 16,
                            color: ctrl.isListening
                                ? Colors.orange
                                : Colors.grey),
                        const SizedBox(width: 6),
                        Text(ctrl.statusMsg,
                            style: TextStyle(
                                fontSize: 13,
                                color: ctrl.isListening
                                    ? Colors.orange
                                    : Colors.grey.shade600)),
                        const Spacer(),
                        if (ctrl.detectedLang.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(ctrl.detectedLang,
                                style: const TextStyle(fontSize: 12)),
                          ),
                      ],
                    ),
                    if (ctrl.liveText.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('"${ctrl.liveText}"',
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade800,
                              fontStyle: FontStyle.italic)),
                    ]
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // ── Table Header ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: const [
                    Expanded(flex: 3, child: Text('Note', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                    Expanded(flex: 1, child: Text('Lang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                    Expanded(flex: 2, child: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.right)),
                    SizedBox(width: 36),
                  ],
                ),
              ),
              const Divider(height: 1),

              // ── Entry List ──
              Expanded(
                child: ctrl.entries.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.mic_none, size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            Text('No entries yet.\nTap mic and speak!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey.shade500)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: ctrl.entries.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 16),
                        itemBuilder: (context, index) {
                          final e = ctrl.entries[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(e.note,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13)),
                                      Text(
                                        '${e.createdAt.hour}:${e.createdAt.minute.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade500),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Text(
                                    e.language.contains('Bengali') ? '🇧🇩' : '🇬🇧',
                                    style: const TextStyle(fontSize: 18),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    '৳ ${e.amount.toStringAsFixed(0)}',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.orange.shade700),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  onTap: () => ctrl.deleteEntry(e.id),
                                  child: Icon(Icons.delete_outline,
                                      size: 20, color: Colors.grey.shade400),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),

          // ── FAB: Mic Button ──
          floatingActionButton: GestureDetector(
            onTapDown: (_) => ctrl.startListening(),
            onTapUp: (_) => ctrl.stopListening(),
            onTapCancel: () => ctrl.stopListening(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: ctrl.isListening ? 80 : 64,
              height: ctrl.isListening ? 80 : 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ctrl.isListening
                    ? Colors.orange.shade400
                    : Colors.orange.shade700,
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.4),
                    blurRadius: ctrl.isListening ? 20 : 8,
                    spreadRadius: ctrl.isListening ? 4 : 0,
                  )
                ],
              ),
              child: Icon(
                ctrl.isListening ? Icons.stop : Icons.mic,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }
}