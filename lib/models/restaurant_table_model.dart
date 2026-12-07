class TableModel {
  final String id;
  final String name;
  final String tableNumber;
  final String section;
  final String sectionName;
  final int capacity;
  final int seats;
  final String shape;
  final String status;
  final String posX;
  final String posY;

  TableModel({
    required this.id,
    required this.name,
    required this.tableNumber,
    required this.section,
    required this.sectionName,
    required this.capacity,
    required this.seats,
    required this.shape,
    required this.status,
    required this.posX,
    required this.posY,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      id: json['id'] as String? ?? '',
      name:
          json['name'] as String? ?? json['table_number'] as String? ?? 'Table',
      tableNumber:
          json['table_number'] as String? ?? json['name'] as String? ?? 'Table',
      section: json['section'] as String? ?? 'Main Dining',
      sectionName: json['section_name'] as String? ??
          json['section'] as String? ??
          'Main Dining',
      capacity: (json['capacity'] as num?)?.toInt() ??
          (json['seats'] as num?)?.toInt() ??
          4,
      seats: (json['seats'] as num?)?.toInt() ??
          (json['capacity'] as num?)?.toInt() ??
          4,
      shape: json['shape'] as String? ?? 'square',
      status: json['status'] as String? ?? 'available',
      posX: json['pos_x'] as String? ?? '0.00',
      posY: json['pos_y'] as String? ?? '0.00',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'table_number': tableNumber,
      'section': section,
      'section_name': sectionName,
      'capacity': capacity,
      'seats': seats,
      'shape': shape,
      'status': status,
      'pos_x': posX,
      'pos_y': posY,
    };
  }
}
