class Supplier {
  final int? id;
  final String name;
  final String? address;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Supplier({this.id, required this.name, this.address, this.createdAt, this.updatedAt});

  factory Supplier.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return DateTime.now();
      return DateTime.tryParse(dateStr) ?? DateTime.now();
    }

    return Supplier(
      id: json['id'],
      name: json['name'] ?? '',
      address: json['address'],
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {'name': name, 'address': address};
    if (id != null) data['id'] = id;
    return data;
  }
}
