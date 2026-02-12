import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'puzzle_logic.dart';
import 'puzzle_tile.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'dart:async';

class PuzzleScreen extends StatefulWidget {
  const PuzzleScreen({super.key});

  @override
  PuzzleScreenState createState() => PuzzleScreenState();
}

class PuzzleScreenState extends State<PuzzleScreen> with PuzzleLogic {
  bool isPaused = false;
  File? selectedImage;
  String? chosenDialogImage = 'assets/images/img_sea.jpg';
  final List<String> imageAssets = [
    'assets/images/img_sea.jpg',
    'assets/images/img_city.jpg',
    'assets/images/img_astro.jpg',
  ];

  @override
  void initState() {
    super.initState();
    initializePuzzle();
    _loadInitialImage();
  }

  Future<double?> getSavedScreenWidth() async {
    var box = Hive.box('myBox');
    return box.get('screenWidth');
  }

  Future<void> _loadInitialImage() async {
    selectedImage = await copyImageToLocalFile(imageAssets[0]);
    setState(() {});
  }

  Future<File> copyImageToLocalFile(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    final buffer = byteData.buffer.asUint8List();

    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/${assetPath.split('/').last}';

    final file = File(filePath);
    await file.writeAsBytes(buffer);

    return file;
  }

  void _chooseImageFromAssets(String assetPath) async {
    setState(() {
      selectedImage = null;
    });
    File imageFile = await copyImageToLocalFile(assetPath);
    setState(() {
      selectedImage = imageFile;
      chosenDialogImage = assetPath;
      initializePuzzle();
    });
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      File? croppedImage = await cropToSquare(File(picked.path));

      if (croppedImage != null) {
        setState(() {
          selectedImage = croppedImage;
          initializePuzzle();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to crop the image")),
        );
      }
    }
  }

  Future<File?> cropToSquare(File imageFile) async {
    try {
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: imageFile.path,
        aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1),
        compressQuality: 100,
        uiSettings: [
          AndroidUiSettings(toolbarTitle: 'Crop Image', lockAspectRatio: true),
          IOSUiSettings(aspectRatioLockEnabled: true),
        ],
      );
      if (croppedFile != null) {
        return File(croppedFile.path);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  void _showImageSelectionDialog() {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),

            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Зураг сонгох',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: imageAssets.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: GestureDetector(
                            onTap: () {
                              _chooseImageFromAssets(imageAssets[index]);
                              Navigator.pop(context);
                            },
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: 200, // adjust this as needed
                                maxWidth: 200,
                              ),
                              child: Container(
                                width: 200,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color:
                                        chosenDialogImage == imageAssets[index]
                                            ? const Color(0xFF2ECC71)
                                            : Colors.grey,
                                    width: 2,
                                  ),
                                  image: DecorationImage(
                                    image: AssetImage(imageAssets[index]),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      pickImage();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    icon: const Icon(Icons.photo_library, color: Colors.white),
                    label: const Text(
                      'Утаснаас сонгох',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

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
    final screenWidthFuture = getSavedScreenWidth();
    return FutureBuilder<double?>(
      future: screenWidthFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final screenWidth = snapshot.data!;
        var tileSize = screenWidth * 0.9 / currentLevel;
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text(
              'Зураг эвлүүлэх',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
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
            children: [
              // SizedBox(height: 200),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:
                      [3, 4, 5].map((level) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: ElevatedButton(
                            onPressed: () => changeLevel(level),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  currentLevel == level
                                      ? const Color(0xFF3498DB)
                                      : const Color.fromARGB(
                                        255,
                                        138,
                                        170,
                                        210,
                                      ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              '${level}x$level',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ),
              Expanded(
                child: Container(
                  child:
                      selectedImage == null
                          ? const Center(child: CircularProgressIndicator())
                          : Center(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(height: 30),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: screenWidth * 0.9,
                                    maxHeight: screenWidth * 0.9,
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withAlpha(51),
                                            blurRadius: 10,
                                            offset: const Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(15),
                                        child:
                                            isVictory
                                                ? Container(
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  child: Image.file(
                                                    selectedImage!,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                                : GridView.builder(
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  gridDelegate:
                                                      SliverGridDelegateWithFixedCrossAxisCount(
                                                        crossAxisCount:
                                                            currentLevel,
                                                      ),
                                                  itemCount: tiles.length,
                                                  itemBuilder: (
                                                    context,
                                                    index,
                                                  ) {
                                                    if (tiles[index] == -1) {
                                                      return Container(
                                                        color: Colors.black12,
                                                      );
                                                    }
                                                    return PuzzleTile(
                                                      image: selectedImage!,
                                                      tileIndex: tiles[index],
                                                      level: currentLevel,
                                                      tileSize: tileSize,
                                                      onTap:
                                                          () =>
                                                              handleMove(index),
                                                    );
                                                  },
                                                ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Хугацаа: ',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          formattedTime,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          'Нүүлтийн тоо: ',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          moves.toString(),
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                ),
              ),
              isVictory
                  ? Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2ECC71).withAlpha(51),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFF2ECC71),
                        width: 1,
                      ),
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
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: _showImageSelectionDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3498DB),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: const Icon(Icons.image, color: Colors.white),
                  label: const Text(
                    'Зураг солих',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
