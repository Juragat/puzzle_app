import 'package:flutter/material.dart';
import 'puzzle_screen.dart';
import 'numPuzzle_screen.dart';
import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

void main() async {
  await Hive.initFlutter(); // Initialize Hive
  runApp(const MyApp());
}

// Save screen width to Hive
Future<void> saveScreenWidth(double width) async {
  var box = await Hive.openBox('myBox');
  await box.put('screenWidth', width);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    saveScreenWidth(screenWidth);

    return MaterialApp(
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String userName = '';
  Box? box;
  bool isProfileOpen = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    box = await Hive.openBox('myBox');
    setState(() {
      userName = box?.get('userName', defaultValue: '') ?? '';
    });
  }

  void _toggleProfile() {
    setState(() {
      isProfileOpen = !isProfileOpen;
    });
  }

  Future<Map<String, dynamic>> _getRecords() async {
    final box = await Hive.openBox('myBox');
    return {
      // Image Puzzle Records
      'img3x3Time': box.get('img3x3Time', defaultValue: 'No record') ?? 'No record',
      'img3x3Moves': box.get('img3x3Moves', defaultValue: 'No record') ?? 'No record',
      'img4x4Time': box.get('img4x4Time', defaultValue: 'No record') ?? 'No record',
      'img4x4Moves': box.get('img4x4Moves', defaultValue: 'No record') ?? 'No record',
      'img5x5Time': box.get('img5x5Time', defaultValue: 'No record') ?? 'No record',
      'img5x5Moves': box.get('img5x5Moves', defaultValue: 'No record') ?? 'No record',
      // Number Puzzle Records
      'numLevel1Time': box.get('numLevel1Time', defaultValue: 'No record') ?? 'No record',
      'numLevel1Moves': box.get('numLevel1Moves', defaultValue: 'No record') ?? 'No record',
      'numLevel2Time': box.get('numLevel2Time', defaultValue: 'No record') ?? 'No record',
      'numLevel2Moves': box.get('numLevel2Moves', defaultValue: 'No record') ?? 'No record',
      'numLevel3Time': box.get('numLevel3Time', defaultValue: 'No record') ?? 'No record',
      'numLevel3Moves': box.get('numLevel3Moves', defaultValue: 'No record') ?? 'No record',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
      appBar: AppBar(
            backgroundColor: Colors.blue,

            title: const Text('Эвлүүлгийн тоглоом', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.person, color: Colors.white,),
                onPressed: _toggleProfile,
              ),
            ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
                Text(
                  'Тоглоом Сонгох'.toUpperCase(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3498DB),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: 250,
                  child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                        MaterialPageRoute(
                          builder: (context) => const PuzzleScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3498DB),
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                      shadowColor: Colors.black.withAlpha(51),
                    ),
                    child: const Text(
                      'Зураг эвлүүлэх',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
            ),
            const SizedBox(height: 20),
                SizedBox(
                  width: 250,
                  child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NumPuzzleScreen(),
                  ),
                );
              },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3498DB),
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                      shadowColor: Colors.black.withAlpha(51),
                    ),
                    child: const Text(
                      'Тоо эвлүүлэх',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Profile Panel
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          right: isProfileOpen ? 0 : -MediaQuery.of(context).size.width * 0.75,
          top: 0,
          bottom: 0,
          width: MediaQuery.of(context).size.width * 0.75,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(26),
                  blurRadius: 10,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.blue,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: _toggleProfile,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (userName.isEmpty) ...[
                          const Text(
                            'Нэрээ оруулна уу',
                            style: TextStyle(
                              color: Colors.blueAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Material(
                            child: TextField(
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                userName = value;
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () async {
                              await box?.put('userName', userName);
                              setState(() {});
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3498DB),
                              minimumSize: const Size(double.infinity, 45),
                            ),
                            child: const Text(
                              'Хадгалах',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ] else ...[
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Сайн уу, $userName!',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueAccent,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blueAccent,
                                ),
                                onPressed: () {
                                  setState(() {
                                    userName =
                                        ''; // This will trigger the name input form
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                        const Divider(),
                        const SizedBox(height: 20),
                        const Text(
                          'Хувийн рекорд',
                          style: TextStyle(
                            color: Colors.purple,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FutureBuilder(
                          future: _getRecords(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            return _buildRecordsSection(snapshot.data!);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecordsSection(Map<String, dynamic> records) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Зураг эвлүүлэх рекорд',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurpleAccent,
          ),
        ),
        const SizedBox(height: 10),
        _buildRecordItem('3x3 ', records['img3x3Time'], records['img3x3Moves']),
        _buildRecordItem('4x4 ', records['img4x4Time'], records['img4x4Moves']),
        _buildRecordItem('5x5 ', records['img5x5Time'], records['img5x5Moves']),
        const SizedBox(height: 20),
        const Text(
          'Тоо эвлүүлэх рекорд',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurpleAccent,
          ),
        ),
        const SizedBox(height: 10),
        _buildRecordItem('Хялбар', records['numLevel1Time'], records['numLevel1Moves']),
        _buildRecordItem('Дунд', records['numLevel2Time'], records['numLevel2Moves']),
        _buildRecordItem('Хүнд', records['numLevel3Time'], records['numLevel3Moves']),
      ],
    );
  }

  Widget _buildRecordItem(String mode, String time, String moves) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mode,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Хугацаа: $time',
            style: const TextStyle(fontSize: 14),
          ),
          Text(
            'Нүүлтийн тоо: $moves',
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
