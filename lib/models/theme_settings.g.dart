// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ThemeSettingsAdapter extends TypeAdapter<ThemeSettings> {
  @override
  final int typeId = 0;

  @override
  ThemeSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ThemeSettings(
      backgroundImagePath: fields[0] as String?,
      backgroundBlur: fields[1] as double,
      backgroundGradientIndex: fields[2] as int,
      buttonShapeIndex: fields[3] as int,
      numberButtonColor: fields[4] as int,
      operatorButtonColor: fields[5] as int,
      scientificButtonColor: fields[6] as int,
      equalButtonColor: fields[7] as int,
      buttonOpacity: fields[8] as double,
      numberLabelColor: fields[9] as int,
      operatorLabelColor: fields[10] as int,
      scientificLabelColor: fields[11] as int,
      fontFamily: fields[12] as String,
      fontSize: fields[13] as double,
      themeName: fields[14] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ThemeSettings obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.backgroundImagePath)
      ..writeByte(1)
      ..write(obj.backgroundBlur)
      ..writeByte(2)
      ..write(obj.backgroundGradientIndex)
      ..writeByte(3)
      ..write(obj.buttonShapeIndex)
      ..writeByte(4)
      ..write(obj.numberButtonColor)
      ..writeByte(5)
      ..write(obj.operatorButtonColor)
      ..writeByte(6)
      ..write(obj.scientificButtonColor)
      ..writeByte(7)
      ..write(obj.equalButtonColor)
      ..writeByte(8)
      ..write(obj.buttonOpacity)
      ..writeByte(9)
      ..write(obj.numberLabelColor)
      ..writeByte(10)
      ..write(obj.operatorLabelColor)
      ..writeByte(11)
      ..write(obj.scientificLabelColor)
      ..writeByte(12)
      ..write(obj.fontFamily)
      ..writeByte(13)
      ..write(obj.fontSize)
      ..writeByte(14)
      ..write(obj.themeName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ThemeSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
