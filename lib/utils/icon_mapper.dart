import 'package:flutter/material.dart';

/// Correspondance entre `iconeCode` (style Lucide) et `IconData` Material.
class MasroufiIcons {
  MasroufiIcons._();

  static const List<String> availableCodes = [
    'utensils',
    'graduation-cap',
    'building-2',
    'zap',
    'fuel',
    'scissors',
    'heart',
    'gift',
    'droplets',
    'plane',
    'car',
    'shield-alert',
    'piggy-bank',
    'coffee',
    'smartphone',
    'stethoscope',
    'shirt',
    'shopping-bag',
    'laptop',
    'trophy',
    'home',
    'compass',
  ];

  static IconData fromCode(String code) {
    switch (code) {
      case 'utensils':
        return Icons.restaurant_rounded;
      case 'graduation-cap':
        return Icons.school_rounded;
      case 'building-2':
        return Icons.apartment_rounded;
      case 'zap':
        return Icons.bolt_rounded;
      case 'fuel':
        return Icons.local_gas_station_rounded;
      case 'scissors':
        return Icons.content_cut_rounded;
      case 'heart':
        return Icons.favorite_rounded;
      case 'gift':
        return Icons.card_giftcard_rounded;
      case 'droplets':
        return Icons.water_drop_rounded;
      case 'plane':
        return Icons.flight_takeoff_rounded;
      case 'car':
        return Icons.directions_car_rounded;
      case 'shield-alert':
        return Icons.health_and_safety_rounded;
      case 'piggy-bank':
        return Icons.savings_rounded;
      case 'coffee':
        return Icons.coffee_rounded;
      case 'smartphone':
        return Icons.smartphone_rounded;
      case 'stethoscope':
        return Icons.medical_services_rounded;
      case 'shirt':
        return Icons.checkroom_rounded;
      case 'shopping-bag':
        return Icons.shopping_bag_rounded;
      case 'laptop':
        return Icons.laptop_mac_rounded;
      case 'trophy':
        return Icons.emoji_events_rounded;
      case 'home':
        return Icons.home_work_rounded;
      case 'compass':
        return Icons.explore_rounded;
      default:
        return Icons.label_rounded;
    }
  }
}
