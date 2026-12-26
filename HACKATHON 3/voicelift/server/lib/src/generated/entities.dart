import 'package:serverpod/serverpod.dart';
import 'protocol.dart';

part 'entities.g.dart';

class ScanRecord extends TableRow {
  String id;
  String text;
  String language;
  double confidence;
  DateTime createdAt;
  String? userId;
  String? imagePath;

  ScanRecord({
    required this.id,
    required this.text,
    required this.language,
    required this.confidence,
    required this.createdAt,
    this.userId,
    this.imagePath,
  });

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'language': language,
        'confidence': confidence,
        'createdAt': createdAt.toIso8601String(),
        if (userId != null) 'userId': userId,
        if (imagePath != null) 'imagePath': imagePath,
      };

  factory ScanRecord.fromJson(Map<String, dynamic> json) => ScanRecord(
        id: json['id'] as String,
        text: json['text'] as String,
        language: json['language'] as String,
        confidence: (json['confidence'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        userId: json['userId'] as String?,
        imagePath: json['imagePath'] as String?,
      );

  @override
  TableRowData get tableData => ScanRecordTableDefinition;

  static const ScanRecordTableDefinition = _ScanRecordTable();
}

class _ScanRecordTable extends TableDefinition {
  const _ScanRecordTable();

  @override
  String get tableName => 'scan_records';

  @override
  List<ColumnDefinition> get columns => [
        ColumnDefinition.string('id', primary: true),
        ColumnDefinition.text('text'),
        ColumnDefinition.string('language'),
        ColumnDefinition.double('confidence'),
        ColumnDefinition.dateTime('created_at'),
        ColumnDefinition.string('user_id', nullable: true),
        ColumnDefinition.string('image_path', nullable: true),
      ];

  String get id => 'id';
}
