import '../models/category.dart';
import '../main.dart';

class CategoryCache {
  static List<Category> current = [
    ...Category.builtIn,
  ];

  static Future<List<Category>> refresh() async {
    current = await getCategories();
    return current;
  }

  static Category byName(String name) {
    final found = current.where((c) => c.name == name);
    if (found.isNotEmpty) return found.first;

    return Category(name: name, iconIndex: 8, colorIndex: 8);
  }
}
