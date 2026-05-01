import 'package:flutter/material.dart';
import 'dart:math';
import 'habit.dart';

class HabitListScreen extends StatefulWidget {
  const HabitListScreen({super.key});

  @override
  State<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends State<HabitListScreen>
    with SingleTickerProviderStateMixin {
  // Daftar habit awal (contoh default)
  final List<Habit> _habits = [
    Habit(id: '1', name: 'Minum air'),
    Habit(id: '2', name: 'Belajar'),
    Habit(id: '3', name: 'Olahraga'),
    Habit(id: '4', name: 'Membaca buku'),
  ];

  final TextEditingController _controller = TextEditingController();

  // ─── Tambah habit baru ─────────────────────────────────────
  void _addHabit() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Tambah Habit Baru'),
          content: TextField(
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Contoh: Belajar Flutter',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onSubmitted: (_) => _submitAdd(ctx),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _controller.clear();
                Navigator.of(ctx).pop();
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => _submitAdd(ctx),
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );
  }

  void _submitAdd(BuildContext ctx) {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    setState(() {
      _habits.add(Habit(
        id: Random().nextInt(999999).toString(),
        name: name,
      ));
    });

    _controller.clear();
    Navigator.of(ctx).pop();

    // Feedback visual
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ "$name" ditambahkan!'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF6C63FF),
      ),
    );
  }

  // ─── Tandai habit selesai / belum ─────────────────────────
  void _toggleHabit(String id) {
    setState(() {
      final habit = _habits.firstWhere((h) => h.id == id);
      habit.isDone = !habit.isDone;
    });
  }

  // ─── Hapus habit ──────────────────────────────────────────
  void _deleteHabit(String id) {
    final habit = _habits.firstWhere((h) => h.id == id);
    setState(() {
      _habits.removeWhere((h) => h.id == id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🗑️ "${habit.name}" dihapus'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.redAccent,
        action: SnackBarAction(
          label: 'Urungkan',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _habits.add(habit);
            });
          },
        ),
      ),
    );
  }

  // ─── UI Utama ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final done = _habits.where((h) => h.isDone).length;
    final total = _habits.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Habit Tracker',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ── Progress header ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: const BoxDecoration(
              color: Color(0xFF6C63FF),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress Hari Ini',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$done / $total habit selesai',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 10,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Daftar habit ──
          Expanded(
            child: _habits.isEmpty
                ? _emptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _habits.length,
                    itemBuilder: (ctx, index) {
                      final habit = _habits[index];
                      return _HabitCard(
                        habit: habit,
                        onToggle: () => _toggleHabit(habit.id),
                        onDelete: () => _deleteHabit(habit.id),
                      );
                    },
                  ),
          ),
        ],
      ),

      // ── Tombol tambah habit ──
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addHabit,
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Habit'),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.checklist_rounded,
              size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Belum ada habit.\nTekan tombol + untuk mulai!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

// ─── Widget card satu habit ─────────────────────────────────
class _HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _HabitCard({
    required this.habit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: habit.isDone
            ? const Color(0xFFE8F5E9)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: habit.isDone
              ? const Color(0xFF66BB6A)
              : const Color(0xFFE0E0E0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        // ✅ Checkbox kiri
        leading: GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: habit.isDone
                  ? const Color(0xFF66BB6A)
                  : Colors.transparent,
              border: Border.all(
                color: habit.isDone
                    ? const Color(0xFF66BB6A)
                    : Colors.grey.shade400,
                width: 2,
              ),
            ),
            child: habit.isDone
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : null,
          ),
        ),

        // Nama habit
        title: Text(
          habit.name,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            decoration: habit.isDone ? TextDecoration.lineThrough : null,
            color: habit.isDone ? Colors.grey : Colors.black87,
          ),
        ),

        subtitle: Text(
          habit.isDone ? 'Sudah dilakukan ✓' : 'Belum dilakukan',
          style: TextStyle(
            fontSize: 12,
            color: habit.isDone
                ? const Color(0xFF66BB6A)
                : Colors.grey.shade500,
          ),
        ),

        // ✖ Tombol hapus kanan
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          color: Colors.redAccent,
          onPressed: onDelete,
          tooltip: 'Hapus habit',
        ),
      ),
    );
  }
}
