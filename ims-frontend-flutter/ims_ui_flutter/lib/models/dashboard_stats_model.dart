class DashboardStats {
  final int totalProducts;
  final double totalSales;
  final int lowStockCount;
  final int totalSuppliers;

  DashboardStats({
    required this.totalProducts,
    required this.totalSales,
    required this.lowStockCount,
    required this.totalSuppliers,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalProducts: json['totalProducts'] ?? 0,
      totalSales: (json['totalSales'] as num?)?.toDouble() ?? 0.0,
      lowStockCount: json['lowStockCount'] ?? 0,
      totalSuppliers: json['totalSuppliers'] ?? 0,
    );
  }
}
