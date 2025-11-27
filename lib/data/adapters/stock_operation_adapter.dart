import 'package:hive/hive.dart';
import 'package:stock_management_app/domain/entities/stock_operation.dart';

class StockOperationAdapter extends TypeAdapter<StockOperation> {
  @override
  final int typeId = 1;

  @override
  StockOperation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return StockOperation(
      id: fields[0] as String,
      productId: fields[1] as String,
      type: OperationType.values[fields[2] as int],
      quantity: fields[3] as int,
      reason: fields[4] as String,
      userId: fields[5] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(fields[6] as int),
    );
  }

  @override
  void write(BinaryWriter writer, StockOperation obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productId)
      ..writeByte(2)
      ..write(obj.type.index)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.reason)
      ..writeByte(5)
      ..write(obj.userId)
      ..writeByte(6)
      ..write(obj.timestamp.millisecondsSinceEpoch);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockOperationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
