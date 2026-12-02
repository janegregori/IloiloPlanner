// IMPORTS
import 'package:flutter/material.dart';



// PLACE INFORMATION MODEL - Holds the destination image and category.
class PlaceInfo {
  const PlaceInfo({
    required this.imageAsset,
    required this.badge,
    required this.badgeColor,
  });

  final String imageAsset;
  final String badge;
  final Color badgeColor;
}





// PLACE CATALOG - Stores destination images and category information.
// Used by Profile and Edit Schedule Trip screens.
class PlaceCatalog {

  // CATEGORY COLORS - Defines the color of each category badge.
  static const _historical = Color(0xFF1E88E5);
  static const _food = Color(0xFFE59A12);
  static const _nature = Color(0xFF00897B);
  static const _leisure = Color(0xFF55995C);





  // DESTINATION CATALOG - Stores information for each destination.
  static const _places = <String, PlaceInfo>{

    // ILOMOCA - Historical category.
    'ILOMOCA': PlaceInfo(
      imageAsset: 'assets/images/search-ilomoca.jpg',
      badge: 'HISTORICAL',
      badgeColor: _historical,
    ),



    // THE GRANARY - Food category.
    'The Granary': PlaceInfo(
      imageAsset: 'assets/images/search-granary.jpg',
      badge: 'FOOD',
      badgeColor: _food,
    ),



    // ILOILO RIVER ESPLANADE - Nature category.
    'Iloilo River Esplanade': PlaceInfo(
      imageAsset: 'assets/images/search-esplanade.jpg',
      badge: 'NATURE',
      badgeColor: _nature,
    ),



    // FESTIVE WALK MALL - Leisure category.
    'Festive Walk Mall': PlaceInfo(
      imageAsset: 'assets/images/search-festive.jpg',
      badge: 'LEISURE',
      badgeColor: _leisure,
    ),
  };





  // DESTINATION LOOKUP - Retrieves information using the destination name.
  // Returns null if the destination is not found.
  static PlaceInfo? lookup(String destination) => _places[destination];
}