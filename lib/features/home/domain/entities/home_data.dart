import 'package:equatable/equatable.dart';

class HomeData extends Equatable {
  final String title;
  final String? subtitle;
  final List<HomeItem> items;

  const HomeData({
    required this.title,
    this.subtitle,
    this.items = const [],
  });

  @override
  List<Object?> get props => [title, subtitle, items];
}

class HomeItem extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;

  const HomeItem({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, name, description, imageUrl];
}