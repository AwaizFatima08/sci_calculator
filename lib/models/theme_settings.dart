import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'theme_settings.g.dart';

enum ButtonShape { round, square, squircle, pill }

@HiveType(typeId: 0)
class ThemeSettings extends HiveObject {
  // Background
  @HiveField(0)
  String? backgroundImagePath;

  @HiveField(1)
  double backgroundBlur;

  @HiveField(2)
  int backgroundGradientIndex; // 0=none, 1=dark, 2=neon, 3=sunset, 4=ocean

  // Button Shape
  @HiveField(3)
  int buttonShapeIndex; // maps to ButtonShape enum

  // Button Colors (stored as int = Color.value)
  @HiveField(4)
  int numberButtonColor;

  @HiveField(5)
  int operatorButtonColor;

  @HiveField(6)
  int scientificButtonColor;

  @HiveField(7)
  int equalButtonColor;

  // Button opacity (glass effect)
  @HiveField(8)
  double buttonOpacity;

  // Label colors
  @HiveField(9)
  int numberLabelColor;

  @HiveField(10)
  int operatorLabelColor;

  @HiveField(11)
  int scientificLabelColor;

  // Font
  @HiveField(12)
  String fontFamily; // e.g. 'Roboto', 'Orbitron', 'Serif'

  @HiveField(13)
  double fontSize;

  // Theme name (for saved presets)
  @HiveField(14)
  String themeName;

  ThemeSettings({
    this.backgroundImagePath,
    this.backgroundBlur = 5.0,
    this.backgroundGradientIndex = 1,
    this.buttonShapeIndex = 0,
    this.numberButtonColor = 0x99FFFFFF,
    this.operatorButtonColor = 0x99FF9500,
    this.scientificButtonColor = 0x995856D6,
    this.equalButtonColor = 0xFF34C759,
    this.buttonOpacity = 0.6,
    this.numberLabelColor = 0xFFFFFFFF,
    this.operatorLabelColor = 0xFFFFFFFF,
    this.scientificLabelColor = 0xFFFFFFFF,
    this.fontFamily = 'Roboto',
    this.fontSize = 18.0,
    this.themeName = 'Default',
  });

  // Helper getters
  ButtonShape get buttonShape => ButtonShape.values[buttonShapeIndex];
  Color get numberButtonColorValue => Color(numberButtonColor);
  Color get operatorButtonColorValue => Color(operatorButtonColor);
  Color get scientificButtonColorValue => Color(scientificButtonColor);
  Color get equalButtonColorValue => Color(equalButtonColor);
  Color get numberLabelColorValue => Color(numberLabelColor);
  Color get operatorLabelColorValue => Color(operatorLabelColor);
  Color get scientificLabelColorValue => Color(scientificLabelColor);

  // Built-in presets
  static ThemeSettings darkPro() => ThemeSettings(
        themeName: 'Dark Pro',
        backgroundGradientIndex: 1,
        buttonShapeIndex: 1,
        numberButtonColor: 0x99222222,
        operatorButtonColor: 0x99FF9500,
        scientificButtonColor: 0x994A4A4A,
        equalButtonColor: 0xFFFF9500,
        fontFamily: 'Roboto',
        fontSize: 18,
      );

  static ThemeSettings neon() => ThemeSettings(
        themeName: 'Neon',
        backgroundGradientIndex: 2,
        buttonShapeIndex: 3,
        numberButtonColor: 0x9900FFCC,
        operatorButtonColor: 0x99FF00FF,
        scientificButtonColor: 0x990066FF,
        equalButtonColor: 0xFF00FFCC,
        numberLabelColor: 0xFF000000,
        operatorLabelColor: 0xFF000000,
        scientificLabelColor: 0xFFFFFFFF,
        fontFamily: 'Monospace',
        fontSize: 16,
      );

  static ThemeSettings minimal() => ThemeSettings(
        themeName: 'Minimal',
        backgroundGradientIndex: 0,
        buttonShapeIndex: 2,
        numberButtonColor: 0xFFF2F2F7,
        operatorButtonColor: 0xFFFF9500,
        scientificButtonColor: 0xFFE5E5EA,
        equalButtonColor: 0xFF34C759,
        numberLabelColor: 0xFF000000,
        operatorLabelColor: 0xFFFFFFFF,
        scientificLabelColor: 0xFF000000,
        fontFamily: 'Serif',
        fontSize: 18,
      );

  static ThemeSettings ocean() => ThemeSettings(
        themeName: 'Ocean',
        backgroundGradientIndex: 4,
        buttonShapeIndex: 0,
        numberButtonColor: 0x990077B6,
        operatorButtonColor: 0x9900B4D8,
        scientificButtonColor: 0x9903045C,
        equalButtonColor: 0xFF0096C7,
        fontFamily: 'Serif',
        fontSize: 18,
      );
}
