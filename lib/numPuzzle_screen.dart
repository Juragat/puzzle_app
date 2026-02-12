import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class NumPuzzleScreen extends StatefulWidget {
  const NumPuzzleScreen({super.key});

  @override
  State<NumPuzzleScreen> createState() => NumPuzzleScreenState();
}

class NumPuzzleScreenState extends State<NumPuzzleScreen> {
  late List<int> tiles;
  int emptyIndex = 8;
  bool isVictory = false;
  bool isPaused = false;
  int currentLevel = 1; // Start with level 1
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

  @override
  void initState() {
    super.initState();
    initializePuzzle();
  }

  void initializePuzzle() {
    tiles = List.generate(9, (index) => index + 1);
    tiles[8] = 0;
    emptyIndex = 8;
    shuffleTiles();
    reset();
    start();
    moves = 0;
  }

  // Check if a tile is adjacent to the empty tile (including diagonals)
  bool isAdjacent(int tileIndex) {
    int emptyRow = emptyIndex ~/ 3;
    int emptyCol = emptyIndex % 3;
    int tileRow = tileIndex ~/ 3;
    int tileCol = tileIndex % 3;

    // Calculate the absolute difference in rows and columns
    int rowDiff = (tileRow - emptyRow).abs();
    int colDiff = (tileCol - emptyCol).abs();

    // A tile is adjacent if it's:
    // 1. Directly adjacent (rowDiff + colDiff == 1), OR
    // 2. Diagonally adjacent (rowDiff == 1 && colDiff == 1)
    return (rowDiff + colDiff == 1) || (rowDiff == 1 && colDiff == 1);
  }

  // First, add this new method to check for direct adjacency (no diagonals)
  bool isDirectlyAdjacent(int tileIndex) {
    int emptyRow = emptyIndex ~/ 3;
    int emptyCol = emptyIndex % 3;
    int tileRow = tileIndex ~/ 3;
    int tileCol = tileIndex % 3;

    // Calculate the absolute difference in rows and columns
    int rowDiff = (tileRow - emptyRow).abs();
    int colDiff = (tileCol - emptyCol).abs();

    // A tile is directly adjacent if it's:
    // Either in the same row with column difference of 1
    // OR in the same column with row difference of 1
    return (rowDiff + colDiff == 1);
  }

  void shuffleTiles() {
    final random = Random();
    if (currentLevel == 1) {
      // Level 1: Random swaps with empty tile
      for (int i = 0; i < 50; i++) {
        int randomTileIndex;
        do {
          randomTileIndex = random.nextInt(9);
        } while (randomTileIndex == emptyIndex);

        // Use directSwapTiles instead of swapTiles to avoid victory checks during shuffling
        directSwapTiles(randomTileIndex, emptyIndex);
        emptyIndex = randomTileIndex;
      }
    } else {
      // Level 2 & 3: Only swap allowed adjacent tiles
      for (int i = 0; i < 100; i++) {
        List<int> adjacentTiles = [];
        for (int j = 0; j < 9; j++) {
          if (j != emptyIndex &&
              (currentLevel == 2 ? isAdjacent(j) : isDirectlyAdjacent(j))) {
            adjacentTiles.add(j);
          }
        }
        if (adjacentTiles.isNotEmpty) {
          int randomAdjacentIndex =
              adjacentTiles[random.nextInt(adjacentTiles.length)];
          // Use directSwapTiles instead of swapTiles to avoid victory checks during shuffling
          directSwapTiles(randomAdjacentIndex, emptyIndex);
          emptyIndex = randomAdjacentIndex;
        }
      }
    }
    setState(() {
      isVictory = false;
    });
  }

  // Add this helper method to swap tiles without checking for victory
  void directSwapTiles(int tileIndex, int emptyTileIndex) {
    // Swap tiles without checking for victory
    final temp = tiles[tileIndex];
    tiles[tileIndex] = tiles[emptyTileIndex];
    tiles[emptyTileIndex] = temp;
  }

  // Modify handleTileTap to include level 3
  void handleTileTap(int index) {
    if (tiles[index] != 0) {
      if (currentLevel == 1 ||
          (currentLevel == 2 && isAdjacent(index)) ||
          (currentLevel == 3 && isDirectlyAdjacent(index))) {
        swapTiles(index, emptyIndex);
      }
    }
  }

  void changeLevel(int level) {
    setState(() {
      currentLevel = level;
      initializePuzzle();
    });
  }

  void swapTiles(int tileIndex, int emptyTileIndex) {
    setState(() {
      // Simply swap the clicked tile with the empty tile
      final temp = tiles[tileIndex];
      tiles[tileIndex] = tiles[emptyTileIndex];
      tiles[emptyTileIndex] = temp;
      emptyIndex = tileIndex;
      moves++;
      checkVictory();
    });
  }

  void checkVictory() {
    // Check if all numbers are in order (1-8) and empty tile is last
    for (int i = 0; i < 8; i++) {
      if (tiles[i] != i + 1) return;
    }
    if (tiles[8] == 0) {
      setState(() => isVictory = true);
      stop();
      _checkAndUpdateRecords();
      showVictoryDialog();
    }
  }

  Future<void> _checkAndUpdateRecords() async {
    final box = await Hive.openBox('myBox');
    String currentMode = 'numLevel$currentLevel';

    final currentTime = formattedTime;
    final currentMoves = moves.toString();
    final bestTime =
        box.get('${currentMode}Time', defaultValue: '99:99') ?? '99:99';
    final bestMoves =
        box.get('${currentMode}Moves', defaultValue: '9999') ?? '9999';

    // Convert time strings to comparable format (seconds)
    int currentTimeInSeconds = _timeToSeconds(currentTime);
    int bestTimeInSeconds = _timeToSeconds(bestTime);

    if (currentTimeInSeconds < bestTimeInSeconds ||
        (currentTimeInSeconds == bestTimeInSeconds &&
            int.parse(currentMoves) < int.parse(bestMoves))) {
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

  void showVictoryDialog() {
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

  // Add this new method for showing pause dialog
  void showPauseDialog() {
    stop();
    setState(() => isPaused = true);
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent closing by tapping outside
      builder:
          (context) => PopScope(
            canPop: false, // Prevent closing with back button
            child: AlertDialog(
              title: Center(
                child: Text(
                  'Түр зогсоогдсон',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3498DB),
                  ),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => isPaused = false);
                      start();
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3498DB),
                      minimumSize: const Size(200, 45),
                    ),
                    icon: const Icon(Icons.play_arrow, color: Colors.white),
                    label: const Text(
                      'Үргэлжлүүлэх',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        isPaused = false;
                        initializePuzzle();
                      });
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3498DB),
                      minimumSize: const Size(200, 45),
                    ),
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    label: const Text(
                      'Дахин эхлүүлэх',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      Navigator.pop(context); // Exit NumPuzzleScreen
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3498DB),
                      minimumSize: const Size(200, 45),
                    ),
                    icon: const Icon(Icons.exit_to_app, color: Colors.white),

                    label: const Text(
                      'Гарах',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Тоо эвлүүлэх',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),

        backgroundColor: const Color(0xFF3498DB),

        actions: [
          IconButton(
            icon: Icon(
              isPaused ? Icons.play_arrow : Icons.pause,
              color: Colors.white,
            ),
            onPressed: showPauseDialog,
          ),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Level selection buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () => changeLevel(1),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      currentLevel == 1
                          ? const Color(0xFF3498DB)
                          : const Color.fromARGB(255, 138, 170, 210),
                ),
                child: const Text(
                  'Хялбар',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () => changeLevel(2),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      currentLevel == 2
                          ? const Color(0xFF3498DB)
                          : const Color.fromARGB(255, 138, 170, 210),
                ),
                child: const Text(
                  'Дунд',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () => changeLevel(3),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      currentLevel == 3
                          ? const Color(0xFF3498DB)
                          : const Color.fromARGB(255, 138, 170, 210),
                ),
                child: const Text(
                  'Хүнд',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Game description
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemCount: 9,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return tiles[index] != 0
                      ? NumberTile(
                        number: tiles[index],
                        onTap: () => handleTileTap(index),
                        // Highlight moveable tiles based on level
                        isHighlighted:
                            (currentLevel == 2 && isAdjacent(index)) ||
                            (currentLevel == 3 && isDirectlyAdjacent(index)),
                      )
                      : const EmptyTile();
                },
              ),
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Row(
                children: [
                  Text(
                    'Хугацаа: ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formattedTime,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    'Нүүлтийн тоо: ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    moves.toString(),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
          isVictory
              ? Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2ECC71).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: const Color(0xFF2ECC71), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.check_circle,
                      color: Color(0xFF2ECC71),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Puzzle Completed!',
                      style: TextStyle(
                        color: Color(0xFF2ECC71),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )
              : Container(height: 40),
        ],
      ),
    );
  }
}

class NumberTile extends StatelessWidget {
  final int number;
  final VoidCallback onTap;
  final bool isHighlighted;

  const NumberTile({
    super.key,
    required this.number,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isHighlighted ? Colors.blue.shade200 : Colors.blue.shade100,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blue.shade200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              number.toString(),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyTile extends StatelessWidget {
  const EmptyTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.blue.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
