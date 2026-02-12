import 'dart:io';
import 'package:flutter/material.dart';

class PuzzleTile extends StatelessWidget {
  final File image;
  final int tileIndex;
  final int level;
  final double tileSize;
  final VoidCallback onTap;

  const PuzzleTile({
    required this.image,
    required this.tileIndex,
    required this.level,
    required this.tileSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    var totalSize = tileSize * level;
    final originalRow = tileIndex ~/ level; // Calculate row
    final originalCol = tileIndex % level; // Calculate column

    // Alignment calculation based on the number of columns and rows
    Alignment alignment = Alignment(
      -1 + (originalCol * 2) / (level - 1), // Spread columns between -1 and 1
      -1 + (originalRow * 2) / (level - 1), // Spread rows between -1 and 1
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.white, // Border color
            width: 0.5, // Border width
          ),
          color: Colors.transparent, // Transparent background color
        ),
        child: ClipRect(
          child: OverflowBox(
            maxWidth: totalSize,
            maxHeight: totalSize,
            alignment: alignment,
            child: Image.file(image, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}
