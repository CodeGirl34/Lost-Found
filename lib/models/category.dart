import 'package:flutter/material.dart';

class Category {
  final String name;
  final int iconIndex;
  final int colorIndex;

  final List<String> keywords;
  final bool custom;
  final String createdBy;

  const Category({
    required this.name,
    required this.iconIndex,
    required this.colorIndex,
    this.keywords = const [],
    this.custom = false,
    this.createdBy = '',
  });

  IconData get icon => iconChoices[iconIndex % iconChoices.length];
  Color get color => colorChoices[colorIndex % colorChoices.length];

  String get docId => name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        name: json['name'] ?? 'Other',
        iconIndex: (json['iconIndex'] ?? 0) as int,
        colorIndex: (json['colorIndex'] ?? 0) as int,
        keywords: (json['keywords'] ?? '')
            .toString()
            .split(',')
            .map((k) => k.trim().toLowerCase())
            .where((k) => k.isNotEmpty)
            .toList(),
        custom: true,
        createdBy: json['createdBy'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'iconIndex': iconIndex,
        'colorIndex': colorIndex,
        'keywords': keywords.join(', '),
        'createdBy': createdBy,
      };

  static const List<IconData> iconChoices = [
    Icons.headphones_rounded,
    Icons.diamond_rounded,
    Icons.key_rounded,
    Icons.badge_rounded,
    Icons.backpack_rounded,
    Icons.local_drink_rounded,
    Icons.menu_book_rounded,
    Icons.checkroom_rounded,
    Icons.category_rounded,
    Icons.umbrella_rounded,
    Icons.sports_soccer_rounded,
    Icons.pets_rounded,
    Icons.directions_bike_rounded,
    Icons.edit_rounded,
    Icons.music_note_rounded,
    Icons.toys_rounded,
    Icons.watch_rounded,
    Icons.palette_rounded,
  ];

  static const List<Color> colorChoices = [
    Color(0xFF4DABF7),
    Color(0xFFF783AC),
    Color(0xFFFFA94D),
    Color(0xFFB197FC),
    Color(0xFFFF8787),
    Color(0xFF38D9A9),
    Color(0xFFFCC419),
    Color(0xFF94D82D),
    Color(0xFFADB5BD),
  ];

  static const List<Category> builtIn = [
    Category(name: 'Electronics', iconIndex: 0, colorIndex: 0, keywords: [
      'phone', 'iphone', 'airpods', 'airpod', 'earbuds', 'headphones',
      'headset', 'charger', 'cable', 'laptop', 'calculator', 'usb',
      'mouse', 'tablet', 'ipad', 'power bank', 'powerbank', 'flash drive',
      'smartwatch', 'kindle', 'camera',
    ]),
    Category(name: 'Accessories', iconIndex: 1, colorIndex: 1, keywords: [
      'earring', 'ring', 'necklace', 'bracelet', 'watch', 'glasses',
      'sunglasses', 'hair clip', 'clip', 'jewelry', 'jewellery', 'chain',
      'pendant', 'anklet', 'brooch', 'hairband', 'scrunchie',
    ]),
    Category(name: 'Keys', iconIndex: 2, colorIndex: 2, keywords: [
      'key', 'keys', 'keychain', 'keyring', 'car key',
    ]),
    Category(name: 'Wallets & IDs', iconIndex: 3, colorIndex: 3, keywords: [
      'wallet', 'id', 'card', 'student card', 'id card', 'license',
      'passport', 'purse', 'cardholder', 'visa',
    ]),
    Category(name: 'Bags', iconIndex: 4, colorIndex: 4, keywords: [
      'bag', 'backpack', 'tote', 'pouch', 'pencil case', 'handbag',
      'suitcase', 'lunchbox', 'lunch box',
    ]),
    Category(name: 'Bottles', iconIndex: 5, colorIndex: 5, keywords: [
      'bottle', 'flask', 'hydro', 'mug', 'cup', 'thermos', 'tumbler',
    ]),
    Category(name: 'Books & Notes', iconIndex: 6, colorIndex: 6, keywords: [
      'book', 'textbook', 'notebook', 'notes', 'novel', 'binder', 'folder',
      'agenda', 'planner', 'copybook',
    ]),
    Category(name: 'Clothing', iconIndex: 7, colorIndex: 7, keywords: [
      'hoodie', 'jacket', 'coat', 'sweater', 'cap', 'hat', 'scarf',
      'shirt', 't-shirt', 'shoes', 'sneakers', 'gloves', 'hijab', 'jumper',
    ]),
    Category(name: 'Other', iconIndex: 8, colorIndex: 8),
  ];

  static Category get other => builtIn.last;

  static Category byName(String name, List<Category> all) =>
      all.firstWhere((c) => c.name == name, orElse: () => other);

  static Category? detect(String text, List<Category> all) {
    final t = text.toLowerCase();
    if (t.trim().isEmpty) return null;
    final ordered = [
      ...all.where((c) => c.custom),
      ...all.where((c) => !c.custom),
    ];
    for (final c in ordered) {
      for (final k in c.keywords) {
        final pattern = RegExp('\\b${RegExp.escape(k)}(s|es)?\\b');
        if (pattern.hasMatch(t)) return c;
      }
    }
    return null;
  }
}
