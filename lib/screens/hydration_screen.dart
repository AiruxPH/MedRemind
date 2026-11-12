import 'package:flutter/material.dart';
import '../database/database_helper.dart';

/// Senior-Friendly, Ultra-Simple, High-Contrast Hydration Screen.
/// Features a massive visual counter for an 8-glass daily target
/// that is saved strictly offline in local SQLite storage.
class HydrationScreen extends StatefulWidget {
  const HydrationScreen({super.key});

  @override
  State<HydrationScreen> createState() => _HydrationScreenState();
}

class _HydrationScreenState extends State<HydrationScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  static const int _targetGlasses = 8;
  static const int _mlPerGlass = 250;

  int _glassesDrunk = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLocalHydration();
  }

  /// Loads today's persisted water intake count directly from local SQLite.
  Future<void> _loadLocalHydration() async {
    try {
      final savedGlasses = await _dbHelper.getHydrationGlasses();
      if (mounted) {
        setState(() {
          _glassesDrunk = savedGlasses;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Updates and persists the current glass count to local SQLite.
  Future<void> _updateCount(int newCount) async {
    final clamped = newCount < 0 ? 0 : (newCount > 24 ? 24 : newCount);
    setState(() {
      _glassesDrunk = clamped;
    });
    await _dbHelper.setHydrationGlasses(clamped);
  }

  Future<void> _addGlass() async {
    await _updateCount(_glassesDrunk + 1);
  }

  Future<void> _removeGlass() async {
    if (_glassesDrunk > 0) {
      await _updateCount(_glassesDrunk - 1);
    }
  }

  Future<void> _resetToday() async {
    await _updateCount(0);
  }

  @override
  Widget build(BuildContext context) {
    final bool goalMet = _glassesDrunk >= _targetGlasses;
    final double progress = (_glassesDrunk / _targetGlasses).clamp(0.0, 1.0);
    final int totalMl = _glassesDrunk * _mlPerGlass;
    final int targetMl = _targetGlasses * _mlPerGlass;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 4,
        toolbarHeight: 70,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Hydration',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              'Offline 8-Glass Daily Goal',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF0284C7),
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Massive Visual Counter Card
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: goalMet ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                          width: 3.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Status Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: goalMet ? const Color(0xFFDCFCE7) : const Color(0xFFE0F2FE),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: goalMet ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              goalMet ? 'DAILY GOAL REACHED! 🎉' : 'DAILY HYDRATION TARGET',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                                color: goalMet ? const Color(0xFF15803D) : const Color(0xFF0284C7),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // MASSIVE NUMERICAL DISPLAY
                          Text(
                            '$_glassesDrunk',
                            style: TextStyle(
                              fontSize: 108,
                              height: 1.0,
                              fontWeight: FontWeight.w900,
                              color: goalMet ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                              letterSpacing: -2,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            'of $_targetGlasses glasses completed',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1E293B),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '$totalMl ml / $targetMl ml total volume',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF64748B),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // High Contrast Progress Bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 20,
                              backgroundColor: const Color(0xFFE2E8F0),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                goalMet ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // 8 Visual Glass Indicators
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: List.generate(_targetGlasses, (index) {
                              final isDrank = index < _glassesDrunk;
                              return Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isDrank ? const Color(0xFF0284C7) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDrank ? const Color(0xFF0369A1) : const Color(0xFFCBD5E1),
                                    width: 2.5,
                                  ),
                                ),
                                child: Icon(
                                  Icons.water_drop_rounded,
                                  color: isDrank ? Colors.white : const Color(0xFF94A3B8),
                                  size: 26,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // MASSIVE PRIMARY ACTION: + 1 GLASS
                    SizedBox(
                      height: 68,
                      child: ElevatedButton.icon(
                        onPressed: _addGlass,
                        icon: const Icon(Icons.add_circle, size: 34),
                        label: const Text(
                          '+1 GLASS (250 ML)',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: Color(0xFF0369A1), width: 2),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // SECONDARY ACTIONS: REMOVE & RESET
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: OutlinedButton.icon(
                              onPressed: _glassesDrunk > 0 ? _removeGlass : null,
                              icon: const Icon(Icons.remove_circle_outline, size: 24),
                              label: const Text(
                                'REMOVE 1',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF0F172A),
                                side: const BorderSide(color: Color(0xFF64748B), width: 2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: OutlinedButton.icon(
                              onPressed: _glassesDrunk > 0 ? _resetToday : null,
                              icon: const Icon(Icons.refresh_rounded, size: 24),
                              label: const Text(
                                'RESET',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFDC2626),
                                side: const BorderSide(color: Color(0xFFDC2626), width: 2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Offline Local Storage Info Note
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.save_rounded, size: 20, color: Color(0xFF475569)),
                          SizedBox(width: 8),
                          Text(
                            'Saved on this device • No internet needed',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
