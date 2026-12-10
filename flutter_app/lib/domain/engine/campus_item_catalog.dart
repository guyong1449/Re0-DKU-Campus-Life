import 'dart:convert';

import '../models/campus_item.dart';
import 'campus_metadata.g.dart';

final campusItems = List<CampusItem>.unmodifiable([
  for (final raw
      in (jsonDecode(campusItemsJson) as Map<String, dynamic>)['items'] as List)
    CampusItem.fromJson(Map<String, dynamic>.from(raw as Map)),
]);

final campusItemsById = Map<String, CampusItem>.unmodifiable({
  for (final item in campusItems) item.id: item,
});

List<CampusItem> get permanentCampusItems =>
    List.unmodifiable(campusItems.where((item) => !item.isConsumable));

List<CampusItem> get consumableCampusItems =>
    List.unmodifiable(campusItems.where((item) => item.isConsumable));

List<CampusItem> get purchasableConsumableCampusItems => List.unmodifiable(
      campusItems.where((item) => item.isConsumable && item.price > 0),
    );

List<CampusItem> get purchasablePermanentCampusItems => List.unmodifiable(
      campusItems.where((item) => !item.isConsumable && item.price > 0),
    );
