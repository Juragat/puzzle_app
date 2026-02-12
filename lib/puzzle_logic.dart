import 'dart:math';
import 'package:flutter/material.dart';
import 'puzzle_screen.dart';
import 'dart:async';
import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

mixin PuzzleLogic on State<PuzzleScreen> {
  late List<int> tiles;
  int currentLevel = 3;
  int emptyIndex = 8;
  bool isVictory = false;
  int seconds = 0;
  int moves = 0;
  Timer? timer;
  bool isRunning = false;

  void onTick() {
    setState(() {});
  }

  void start() {
    if (!isRunning) {
      isRunning = true;
      timer = Timer.periodic(Duration(seconds: 1), (_) {
        seconds++;
        onTick();
      });
    }
  }

  void stop() {
    if (isRunning) {
      isRunning = false;
      timer?.cancel();
    }
  }

  void reset() {
    stop();
    seconds = 0;
    onTick();
  }

  void togglePause() {
    if (isRunning) {
      stop(); // pause
    } else {
      start(); // resume
    }
  }

  String get formattedTime {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void initializePuzzle() {
    final size = currentLevel * currentLevel;
    // Generate all tile indices (0 to size-1)
    tiles = List.generate(size, (index) => index);
    // Set the last tile as empty
    emptyIndex = size - 1;
    tiles[emptyIndex] = -1;
    shuffleTiles();
    reset();
    start();
    moves = 0;
  }

    Future<void> _checkAndUpdateRecords() async {
    final box = await Hive.openBox('myBox');
    String currentMode = '';
    switch (currentLevel) {
      case 3:
        currentMode = 'img3x3';
        break;
      case 4:
        currentMode = 'img4x4';
        break;
      case 5:
        currentMode = 'img5x5';
        break;
    }

    final currentTime = formattedTime;
    final currentMoves = moves.toString();
    final bestTime = box.get('${currentMode}Time', defaultValue: '99:99') ?? '99:99';
    final bestMoves = box.get('${currentMode}Moves', defaultValue: '9999') ?? '9999';

    // Convert time strings to comparable format (seconds)
    int currentTimeInSeconds = _timeToSeconds(currentTime);
    int bestTimeInSeconds = _timeToSeconds(bestTime);

    if (currentTimeInSeconds < bestTimeInSeconds || 
        (currentTimeInSeconds == bestTimeInSeconds && int.parse(currentMoves) < int.parse(bestMoves))) {
      await box.put('${currentMode}Time', currentTime);
      await box.put('${currentMode}Moves', currentMoves);
    }
  }

  int _timeToSeconds(String time) {
    List<String> parts = time.split(':');
    int minutes = int.parse(parts[0]);
    int seconds = int.parse(parts[1]);
    return minutes * 60 + seconds;
  }

  void checkVictory() {
    for (int i = 0; i < tiles.length; i++) {
      if (i != emptyIndex && tiles[i] != i) return;
    }
    setState(() => isVictory = true);
    stop();
    _checkAndUpdateRecords();
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Баяр хүргэе!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Та тоглоомыг хожлоо!'),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text('Хугацаа:'), Text('$formattedTime')],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text('Нүүлтийн тоо:'), Text('$moves')],
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  void shuffleTiles() {
    final random = Random();
    for (int i = 0; i < 1000; i++) {
      final possibleMoves = getPossibleMoves();
      final move = possibleMoves[random.nextInt(possibleMoves.length)];
      swapTiles(move, emptyIndex);
      emptyIndex = move;
    }
    setState(() => isVictory = false);
  }

  List<int> getPossibleMoves() {
    final moves = <int>[];
    final row = emptyIndex ~/ currentLevel;
    final col = emptyIndex % currentLevel;

    if (row > 0) moves.add(emptyIndex - currentLevel);
    if (row < currentLevel - 1) moves.add(emptyIndex + currentLevel);
    if (col > 0) moves.add(emptyIndex - 1);
    if (col < currentLevel - 1) moves.add(emptyIndex + 1);

    return moves;
  }

  void swapTiles(int a, int b) {
    final temp = tiles[a];
    tiles[a] = tiles[b];
    tiles[b] = temp;
    moves++;
  }

  void handleMove(int index) {
    final possibleMoves = getPossibleMoves();
    if (possibleMoves.contains(index)) {
      swapTiles(index, emptyIndex);
      setState(() {
        emptyIndex = index;
        checkVictory();
      });
    }
  }

  void changeLevel(int level) {
    setState(() {
      currentLevel = level;
      initializePuzzle();
    });
  }
}
