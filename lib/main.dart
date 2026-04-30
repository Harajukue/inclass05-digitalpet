// In-Class Activity #05 — Digital Pet App
// CSC 4360 — Mobile App Development — Spring 2026
// Luci Liu

import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  State<DigitalPetApp> createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 100; // Part 2: energy bar

  String _selectedActivity = 'Play';
  bool _gameOver = false;
  bool _gameWon = false;
  int _happySeconds = 0; // tracks consecutive seconds above 80 (need 180 = 3 min)

  final TextEditingController _nameCtrl = TextEditingController();
  Timer? _hungerTimer;
  Timer? _secondTimer;

  @override
  void initState() {
    super.initState();
    // Auto-hunger: +10 every 30 seconds (Part 1 requirement)
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_gameOver && !_gameWon && mounted) {
        setState(() {
          hungerLevel = (hungerLevel + 10).clamp(0, 100);
          _checkLoss();
        });
      }
    });
    // Win condition tracker: 3 minutes of happiness > 80
    _secondTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_gameOver && !_gameWon && mounted) {
        setState(() {
          if (happinessLevel > 80) {
            _happySeconds++;
            if (_happySeconds >= 180) _gameWon = true;
          } else {
            _happySeconds = 0;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    // Cancel timers to prevent memory leaks when widget leaves the tree
    _hungerTimer?.cancel();
    _secondTimer?.cancel();
    _nameCtrl.dispose();
    super.dispose();
  }

  // Part 1: color based on happiness (used by ColorFiltered + AppBar)
  Color _moodColor() {
    if (happinessLevel > 70) return Colors.green;
    if (happinessLevel >= 30) return Colors.yellow;
    return Colors.red;
  }

  String _moodText() {
    if (happinessLevel > 70) return 'Happy 😊';
    if (happinessLevel >= 30) return 'Neutral 😐';
    return 'Unhappy 😢';
  }

  void _checkLoss() {
    if (hungerLevel >= 100 && happinessLevel <= 10) _gameOver = true;
  }

  void _playWithPet() {
    if (_gameOver || _gameWon) return;
    setState(() {
      happinessLevel = (happinessLevel + 10).clamp(0, 100);
      energyLevel = (energyLevel - 10).clamp(0, 100);
      hungerLevel = (hungerLevel + 5).clamp(0, 100);
      _checkLoss();
    });
  }

  void _feedPet() {
    if (_gameOver || _gameWon) return;
    setState(() {
      hungerLevel = (hungerLevel - 10).clamp(0, 100);
      if (hungerLevel < 30) {
        happinessLevel = (happinessLevel - 20).clamp(0, 100);
      } else {
        happinessLevel = (happinessLevel + 10).clamp(0, 100);
      }
      _checkLoss();
    });
  }

  // Part 2: activity-specific state changes
  void _doActivity() {
    if (_gameOver || _gameWon) return;
    switch (_selectedActivity) {
      case 'Play':
        _playWithPet();
      case 'Feed':
        _feedPet();
      case 'Run':
        setState(() {
          happinessLevel = (happinessLevel + 15).clamp(0, 100);
          energyLevel = (energyLevel - 20).clamp(0, 100);
          hungerLevel = (hungerLevel + 10).clamp(0, 100);
          _checkLoss();
        });
      case 'Sleep':
        setState(() {
          energyLevel = (energyLevel + 30).clamp(0, 100);
          hungerLevel = (hungerLevel + 5).clamp(0, 100);
          happinessLevel = (happinessLevel + 5).clamp(0, 100);
          _checkLoss();
        });
    }
  }

  void _resetGame() {
    setState(() {
      petName = "Your Pet";
      happinessLevel = 50;
      hungerLevel = 50;
      energyLevel = 100;
      _gameOver = false;
      _gameWon = false;
      _happySeconds = 0;
    });
  }

  IconData _activityIcon() {
    switch (_selectedActivity) {
      case 'Run':
        return Icons.directions_run;
      case 'Sleep':
        return Icons.bedtime;
      case 'Feed':
        return Icons.restaurant;
      default:
        return Icons.sports_esports;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Pet'),
        backgroundColor: _moodColor().withOpacity(0.75),
        foregroundColor: Colors.black87,
      ),
      body: _gameOver
          ? _buildEndScreen(won: false)
          : _gameWon
              ? _buildEndScreen(won: true)
              : _buildGame(),
    );
  }

  Widget _buildGame() {
    final minsLeft = ((180 - _happySeconds) / 60).ceil();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Name customization
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Give your pet a name',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                  onSubmitted: (_) => _setName(),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _setName,
                child: const Text('Set'),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Pet name + mood indicator
          Text(
            petName,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            _moodText(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22),
          ),

          const SizedBox(height: 16),

          // Pet image with ColorFiltered mood tint
          Center(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                _moodColor(),
                BlendMode.modulate,
              ),
              child: Image.asset(
                'assets/pet_image.png',
                width: 200,
                height: 200,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Win progress hint
          if (happinessLevel > 80)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                '🏆 Keep happy for $minsLeft more min to WIN!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.green, fontWeight: FontWeight.bold),
              ),
            ),

          // Stat bars (Part 2 includes Energy)
          _StatBar(
              label: 'Happiness',
              value: happinessLevel,
              color: Colors.pink.shade400),
          const SizedBox(height: 8),
          _StatBar(
              label: 'Hunger',
              value: hungerLevel,
              color: Colors.orange.shade600),
          const SizedBox(height: 8),
          _StatBar(
              label: 'Energy',
              value: energyLevel,
              color: Colors.blue.shade500),

          const SizedBox(height: 24),

          // Part 2: Activity dropdown
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Activity: ',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              DropdownButton<String>(
                value: _selectedActivity,
                items: ['Play', 'Feed', 'Run', 'Sleep']
                    .map((a) => DropdownMenuItem(
                        value: a, child: Text(a)))
                    .toList(),
                onChanged: (v) => setState(
                    () => _selectedActivity = v ?? _selectedActivity),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Do activity button
          ElevatedButton.icon(
            icon: Icon(_activityIcon()),
            label: Text('Do: $_selectedActivity',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _doActivity,
          ),

          const SizedBox(height: 10),

          // Quick action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.sports_esports),
                  label: const Text('Play'),
                  onPressed: _playWithPet,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.restaurant),
                  label: const Text('Feed'),
                  onPressed: _feedPet,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _setName() {
    if (_nameCtrl.text.trim().isNotEmpty) {
      setState(() => petName = _nameCtrl.text.trim());
      _nameCtrl.clear();
      FocusScope.of(context).unfocus();
    }
  }

  Widget _buildEndScreen({required bool won}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              won ? '🏆 YOU WIN!' : '💀 GAME OVER',
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: won ? Colors.green : Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              won
                  ? '$petName is thriving and happy! 🎉'
                  : '$petName got too hungry and sad... 😢',
              style: const TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(won ? 'Play Again' : 'Try Again'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _resetGame,
            ),
          ],
        ),
      ),
    );
  }
}

// Part 2: reusable stat bar widget
class _StatBar extends StatelessWidget {
  const _StatBar(
      {required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: $value / 100',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 14,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
