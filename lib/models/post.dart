import 'dart:convert';
import 'dart:typed_data';

class Post {
  final String id;
  final String type;
  final String title;
  final String description;
  final String category;
  final String location;

  final String date;
  final String contact;
  final bool resolved;
  final String ownerId;
  final String ownerEmail;

  final String photo;

  Post({
    required this.id,
    required this.type,
    required this.title,
    this.description = '',
    this.category = 'Other',
    required this.location,
    required this.date,
    required this.contact,
    this.resolved = false,
    required this.ownerId,
    required this.ownerEmail,
    this.photo = '',
  });

  bool get isLost => type == 'lost';

  factory Post.fromJson(String id, Map<String, dynamic> json) {
    return Post(
      id: id,
      type: json['type'] ?? 'lost',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'Other',
      location: json['location'] ?? '',
      date: json['date'] ?? '',
      contact: json['contact'] ?? '',
      resolved: json['resolved'] ?? false,
      ownerId: json['ownerId'] ?? '',
      ownerEmail: json['ownerEmail'] ?? '',
      photo: json['photo'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'title': title,
        'description': description,
        'category': category,
        'location': location,
        'date': date,
        'contact': contact,
        'resolved': resolved,
        'ownerId': ownerId,
        'ownerEmail': ownerEmail,
        'photo': photo,
      };

  bool get hasPhoto => photo.isNotEmpty;

  late final Uint8List? photoBytes =
      hasPhoto ? base64Decode(photo) : null;

  Post copyWith({bool? resolved}) => Post(
        id: id,
        type: type,
        title: title,
        description: description,
        category: category,
        location: location,
        date: date,
        contact: contact,
        resolved: resolved ?? this.resolved,
        ownerId: ownerId,
        ownerEmail: ownerEmail,
        photo: photo,
      );

  DateTime get dateTime => DateTime.tryParse(date) ?? DateTime.now();

  String get friendlyDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = today.difference(dateTime).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7) return '$days days ago';
    if (days < 14) return 'Last week';
    return date;
  }

  static String formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
