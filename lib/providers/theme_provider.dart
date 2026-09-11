import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/theme_settings.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeSettings _current = ThemeSettings();
  ThemeSettings get current => _current;

  List<ThemeSettings> get builtInPresets => [
    ThemeSettings(themeName: 'Default'),
    ThemeSettings.darkPro(),
    ThemeSettings.neon(),
    ThemeSettings.minimal(),
    ThemeSettings.ocean(),
  ];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    // Load saved values or use defaults
    _current = ThemeSettings(
      backgroundImagePath: prefs.getString('bgImage'),
      backgroundBlur:      prefs.getDouble('bgBlur') ?? 5.0,
      backgroundGradientIndex: prefs.getInt('bgGrad') ?? 1,
      buttonShapeIndex:    prefs.getInt('btnShape') ?? 0,
      numberButtonColor:   prefs.getInt('numBtnColor') ?? 0x99FFFFFF,
      operatorButtonColor: prefs.getInt('opBtnColor') ?? 0x99FF9500,
      scientificButtonColor: prefs.getInt('sciBtnColor') ?? 0x995856D6,
      equalButtonColor:    prefs.getInt('eqBtnColor') ?? 0xFF34C759,
      buttonOpacity:       prefs.getDouble('btnOpacity') ?? 0.6,
      numberLabelColor:    prefs.getInt('numLblColor') ?? 0xFFFFFFFF,
      operatorLabelColor:  prefs.getInt('opLblColor') ?? 0xFFFFFFFF,
      scientificLabelColor: prefs.getInt('sciLblColor') ?? 0xFFFFFFFF,
      fontFamily:          prefs.getString('fontFamily') ?? 'Roboto',
      fontSize:            prefs.getDouble('fontSize') ?? 18.0,
      themeName:           prefs.getString('themeName') ?? 'Default',
    );
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('bgImage',       _current.backgroundImagePath ?? '');
    await prefs.setDouble('bgBlur',        _current.backgroundBlur);
    await prefs.setInt('bgGrad',           _current.backgroundGradientIndex);
    await prefs.setInt('btnShape',         _current.buttonShapeIndex);
    await prefs.setInt('numBtnColor',      _current.numberButtonColor);
    await prefs.setInt('opBtnColor',       _current.operatorButtonColor);
    await prefs.setInt('sciBtnColor',      _current.scientificButtonColor);
    await prefs.setInt('eqBtnColor',       _current.equalButtonColor);
    await prefs.setDouble('btnOpacity',    _current.buttonOpacity);
    await prefs.setInt('numLblColor',      _current.numberLabelColor);
    await prefs.setInt('opLblColor',       _current.operatorLabelColor);
    await prefs.setInt('sciLblColor',      _current.scientificLabelColor);
    await prefs.setString('fontFamily',    _current.fontFamily);
    await prefs.setDouble('fontSize',      _current.fontSize);
    await prefs.setString('themeName',     _current.themeName);
    notifyListeners();
  }

  Future<void> applyPreset(ThemeSettings p) async {
    _current = ThemeSettings(
      themeName: p.themeName,
      backgroundImagePath: p.backgroundImagePath,
      backgroundBlur: p.backgroundBlur,
      backgroundGradientIndex: p.backgroundGradientIndex,
      buttonShapeIndex: p.buttonShapeIndex,
      numberButtonColor: p.numberButtonColor,
      operatorButtonColor: p.operatorButtonColor,
      scientificButtonColor: p.scientificButtonColor,
      equalButtonColor: p.equalButtonColor,
      buttonOpacity: p.buttonOpacity,
      numberLabelColor: p.numberLabelColor,
      operatorLabelColor: p.operatorLabelColor,
      scientificLabelColor: p.scientificLabelColor,
      fontFamily: p.fontFamily,
      fontSize: p.fontSize,
    );
    await _save();
  }

  Future<void> updateTheme(ThemeSettings s) async {
    _current = s;
    await _save();
  }

  /// Copies [pickedFile] into this app's own documents directory (so it
  /// survives OS cache clears, unlike the volatile path image_picker
  /// returns) and deletes the previous background file, if any.
  Future<void> setBackgroundImageFile(File pickedFile) async {
    final oldPath = _current.backgroundImagePath;
    final docsDir = await getApplicationDocumentsDirectory();
    final backgroundsDir = Directory('${docsDir.path}/backgrounds');
    if (!await backgroundsDir.exists()) {
      await backgroundsDir.create(recursive: true);
    }
    final ext = pickedFile.path.contains('.')
        ? pickedFile.path.split('.').last
        : 'jpg';
    final newPath =
        '${backgroundsDir.path}/bg_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await pickedFile.copy(newPath);

    _current = _current.copyWith(backgroundImagePath: newPath);
    await _save();
    await _deleteFileIfExists(oldPath);
  }

  Future<void> clearBackgroundImage() async {
    final oldPath = _current.backgroundImagePath;
    _current = _current.copyWith(clearBackgroundImage: true);
    await _save();
    await _deleteFileIfExists(oldPath);
  }

  Future<void> _deleteFileIfExists(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Best-effort cleanup only — a failed delete just leaves an orphaned
      // file behind, it doesn't affect correctness.
    }
  }

  void setBlur(double v) {
    _current = _current.copyWith(backgroundBlur: v);
    _save();
  }

  void setButtonShape(int v) {
    _current = _current.copyWith(buttonShapeIndex: v);
    _save();
  }

  void setButtonOpacity(double v) {
    _current = _current.copyWith(buttonOpacity: v);
    _save();
  }

  void setFontFamily(String v) {
    _current = _current.copyWith(fontFamily: v);
    _save();
  }

  void setFontSize(double v) {
    _current = _current.copyWith(fontSize: v);
    _save();
  }

  void setBackgroundGradientIndex(int v) {
    _current = _current.copyWith(backgroundGradientIndex: v);
    _save();
  }

  void setNumberButtonColor(Color c) {
    _current = _current.copyWith(numberButtonColor: c.value);
    _save();
  }

  void setOperatorButtonColor(Color c) {
    _current = _current.copyWith(operatorButtonColor: c.value);
    _save();
  }

  void setScientificButtonColor(Color c) {
    _current = _current.copyWith(scientificButtonColor: c.value);
    _save();
  }

  void setEqualButtonColor(Color c) {
    _current = _current.copyWith(equalButtonColor: c.value);
    _save();
  }

  void setNumberLabelColor(Color c) {
    _current = _current.copyWith(numberLabelColor: c.value);
    _save();
  }

  void setOperatorLabelColor(Color c) {
    _current = _current.copyWith(operatorLabelColor: c.value);
    _save();
  }

  void setScientificLabelColor(Color c) {
    _current = _current.copyWith(scientificLabelColor: c.value);
    _save();
  }
}
