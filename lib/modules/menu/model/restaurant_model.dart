class RestaurantModel {
  final String id;
  final String name;
  final String logoUrl;
  final bool isOpen;
  final String status;
  final double deliveryFee;
  final String estimatedTime;

  RestaurantModel({
    required this.id,
    required this.name,
    this.logoUrl = '',
    this.isOpen = true,
    this.status = 'Aberto',
    this.deliveryFee = 0,
    this.estimatedTime = '30-45 min',
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      logoUrl: json['logo_url'] ?? '',
      isOpen: json['is_open'] ?? true,
      status: json['status'] ?? 'Aberto',
      deliveryFee: (json['delivery_fee'] ?? 0).toDouble(),
      estimatedTime: json['estimated_time'] ?? '30-45 min',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo_url': logoUrl,
      'is_open': isOpen,
      'status': status,
      'delivery_fee': deliveryFee,
      'estimated_time': estimatedTime,
    };
  }
}
