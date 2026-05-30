import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/home_data.dart';

@JsonSerializable()
class HomeDataModel extends HomeData {
  const HomeDataModel({
    required super.title,
    super.subtitle,
    super.items,
  });

  factory HomeDataModel.fromJson(Map<String, dynamic> json) {
    return HomeDataModel(
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => HomeItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'subtitle': subtitle,
      'items': items,
    };
  }
}

@JsonSerializable()
class HomeItemModel extends HomeItem {
  const HomeItemModel({
    required super.id,
    required super.name,
    super.description,
    super.imageUrl,
  });

  factory HomeItemModel.fromJson(Map<String, dynamic> json) {
    return HomeItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_url': imageUrl,
    };
  }
}
