class MenuItemModel {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isAvailable;
  final List<ExtraOptionModel> extras;

  MenuItemModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl = '',
    this.isAvailable = true,
    this.extras = const [],
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'] ?? '',
      categoryId: json['category_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['image_url'] ?? '',
      isAvailable: json['is_available'] ?? true,
      extras:
          (json['extras'] as List<dynamic>?)
              ?.map((e) => ExtraOptionModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'extras': extras.map((e) => e.toJson()).toList(),
    };
  }

  MenuItemModel copyWith({
    String? id,
    String? categoryId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isAvailable,
    List<ExtraOptionModel>? extras,
  }) {
    return MenuItemModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      extras: extras ?? this.extras,
    );
  }
}

class ExtraOptionModel {
  final String id;
  final String name;
  final double price;
  final bool isSelected;

  ExtraOptionModel({
    required this.id,
    required this.name,
    required this.price,
    this.isSelected = false,
  });

  factory ExtraOptionModel.fromJson(Map<String, dynamic> json) {
    return ExtraOptionModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      isSelected: json['is_selected'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'price': price, 'is_selected': isSelected};
  }

  ExtraOptionModel copyWith({
    String? id,
    String? name,
    double? price,
    bool? isSelected,
  }) {
    return ExtraOptionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
