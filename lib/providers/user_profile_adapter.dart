import 'package:hive/hive.dart';
import 'user_provider.dart';

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 0;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfile(
      id: fields[0] as String,
      name: fields[1] as String,
      email: fields[2] as String,
      phone: fields[3] as String?,
      profileImage: fields[4] as String?,
      dateOfBirth: fields[5] as String?,
      gender: fields[6] as String?,
      isPhoneVerified: fields[7] as bool? ?? false,
      isEmailVerified: fields[8] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer.writeByte(9);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.name);
    writer.writeByte(2);
    writer.write(obj.email);
    writer.writeByte(3);
    writer.write(obj.phone);
    writer.writeByte(4);
    writer.write(obj.profileImage);
    writer.writeByte(5);
    writer.write(obj.dateOfBirth);
    writer.writeByte(6);
    writer.write(obj.gender);
    writer.writeByte(7);
    writer.write(obj.isPhoneVerified);
    writer.writeByte(8);
    writer.write(obj.isEmailVerified);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
