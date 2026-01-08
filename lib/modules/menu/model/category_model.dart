class CategoryModel {
  final String id;
  final String name;
  final int productCount;
  final int sortOrder;

  CategoryModel({
    required this.id,
    required this.name,
    this.productCount = 0,
    this.sortOrder = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      productCount: json['product_count'] ?? 0,
      sortOrder: json['sort_order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'product_count': productCount,
      'sort_order': sortOrder,
    };
  }
}
