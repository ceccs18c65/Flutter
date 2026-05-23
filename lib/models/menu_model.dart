class Addon {
  final int id;
  final String name;
  final String price;

  Addon({required this.id, required this.name, required this.price});

  factory Addon.fromJson(Map<String, dynamic> json) {
    return Addon(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      price: json['price'] ?? '0',
    );
  }
}

class Dish {
  final int id;
  final String name;
  final String price;
  final String currency;
  final int calories;
  final String description;
  final List<Addon> addons;
  final String imageUrl;
  final bool customizationsAvailable;
  final bool isVeg;

  Dish({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.calories,
    required this.description,
    required this.addons,
    required this.imageUrl,
    required this.customizationsAvailable,
    required this.isVeg,
  });

  factory Dish.fromJson(Map<String, dynamic> json) {
    return Dish(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      price: json['price'] ?? '0',
      currency: 'INR',
      calories: json['calories'] ?? 0,
      description: json['description'] ?? '',
      addons: (json['addons'] as List<dynamic>? ?? [])
          .map((a) => Addon.fromJson(a as Map<String, dynamic>))
          .toList(),
      imageUrl: json['image_url'] ?? '',
      customizationsAvailable:
          json['customizations_available'] as bool? ?? false,
      isVeg: json['is_veg'] as bool? ?? false,
    );
  }
}

class Category {
  final int id;
  final String name;
  final List<Dish> dishes;

  Category({required this.id, required this.name, required this.dishes});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      dishes: (json['dishes'] as List<dynamic>? ?? [])
          .map((d) => Dish.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MenuData {
  final List<Category> categories;

  MenuData({required this.categories});

  factory MenuData.fromJson(Map<String, dynamic> json) {
    return MenuData(
      categories: (json['categories'] as List<dynamic>? ?? [])
          .map((c) => Category.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }
}
