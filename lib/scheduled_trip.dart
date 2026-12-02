// IMPORTS
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'local_auth.dart';



// SCHEDULED TRIP MODEL - Stores scheduled trip information.
class ScheduledTrip {
  const ScheduledTrip({
    this.id = '',
    required this.destination,
    required this.location,
    required this.dateTime,
    this.createdAt,
  });



  // TRIP INFORMATION
  final String id;
  final String destination;
  final String location;
  final DateTime dateTime;
  final DateTime? createdAt;



  // JSON CONVERSION - Converts trip information for local storage.
  Map<String, Object> toJson() => {
    'id': id,
    'destination': destination,
    'location': location,
    'dateTime': dateTime.toIso8601String(),
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
  };



  // JSON RETRIEVAL - Converts saved JSON into a ScheduledTrip object.
  factory ScheduledTrip.fromJson(Map<String, dynamic> json) {
    return ScheduledTrip(
      id: json['id'] as String? ?? '',
      destination: json['destination'] as String,
      location: json['location'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      createdAt:
          json['createdAt'] == null
              ? null
              : DateTime.parse(json['createdAt'] as String),
    );
  }
}





// VISITED PLACE MODEL - Stores visited destination information.
class VisitedPlace {
  const VisitedPlace({
    required this.destination,
    required this.location,
    required this.visitedAt,
  });



  // VISITED PLACE INFORMATION
  final String destination;
  final String location;
  final DateTime visitedAt;



  // JSON CONVERSION - Converts visited place information for storage.
  Map<String, Object> toJson() => {
    'destination': destination,
    'location': location,
    'visitedAt': visitedAt.toIso8601String(),
  };



  // JSON RETRIEVAL - Converts saved JSON into a VisitedPlace object.
  factory VisitedPlace.fromJson(Map<String, dynamic> json) {
    return VisitedPlace(
      destination: json['destination'] as String,
      location: json['location'] as String,
      visitedAt: DateTime.parse(json['visitedAt'] as String),
    );
  }
}





// SEARCH NAVIGATION MODEL - Stores the selected tab and focus date.
class SearchNavigationResult {
  const SearchNavigationResult({required this.selectedTab, this.focusDate});

  final int selectedTab;
  final DateTime? focusDate;
}





// SCHEDULED TRIP STORE - Manages trips, notifications, and visited places.
class ScheduledTripStore {

  // LOCAL STORAGE - Uses SharedPreferences to store information.
  static const _legacyStorageKey = 'iloilo.scheduledTrips.v1';
  static final _storage = SharedPreferencesAsync();
  static var _lastIdTimestamp = 0;



  // ACCOUNT SCOPE - Separates stored information for each account.
  static Future<String> _scope() async =>
      await LocalAuth.currentEmail() ?? 'guest';



  // SCHEDULED TRIPS STORAGE KEY
  static Future<String> _storageKey() async =>
      'iloilo.scheduledTrips.v2.${await _scope()}';



  // READ NOTIFICATIONS STORAGE KEY
  static Future<String> _readNotificationsKey() async =>
      'iloilo.readNotifications.v2.${await _scope()}';



  // VISITED PLACES STORAGE KEY
  static Future<String> _visitedKey() async =>
      'iloilo.visitedPlaces.v1.${await _scope()}';





  // TRIP ID GENERATION - Creates a unique ID for each scheduled trip.
  static String createId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastIdTimestamp = now > _lastIdTimestamp ? now : _lastIdTimestamp + 1;
    return 'trip-$_lastIdTimestamp';
  }





  // LOAD SCHEDULED TRIPS - Used by Home and Planner screens.
  static Future<List<ScheduledTrip>> load() async {

    // RETRIEVE SAVED TRIPS
    final key = await _storageKey();
    var saved = await _storage.getString(key);



    // STORAGE MIGRATION - Moves old shared trips to the current account.
    if (saved == null) {
      final legacy = await _storage.getString(_legacyStorageKey);
      if (legacy != null && legacy.isNotEmpty) {
        await _storage.setString(key, legacy);
        await _storage.remove(_legacyStorageKey);
        saved = legacy;
      }
    }



    // EMPTY STORAGE CHECK
    if (saved == null || saved.isEmpty) return [];



    // JSON DECODING - Converts saved information into scheduled trips.
    final decoded = jsonDecode(saved) as List<dynamic>;
    final trips =
        decoded
            .map((item) => ScheduledTrip.fromJson(item as Map<String, dynamic>))
            .toList();



    // TRIP NORMALIZATION - Adds missing IDs and creation dates.
    var changed = false;
    final normalized =
        trips.map((trip) {
          if (trip.id.isNotEmpty && trip.createdAt != null) return trip;
          changed = true;
          return ScheduledTrip(
            id: trip.id.isEmpty ? createId() : trip.id,
            destination: trip.destination,
            location: trip.location,
            dateTime: trip.dateTime,
            createdAt: trip.createdAt ?? DateTime.now(),
          );
        }).toList();



    // SAVE AND RETURN TRIPS
    if (changed) await _save(normalized);
    return normalized;
  }





  // LOAD READ NOTIFICATIONS - Retrieves previously read notification IDs.
  static Future<Set<String>> loadReadNotificationIds() async {
    final ids = await _storage.getStringList(await _readNotificationsKey());
    return ids?.toSet() ?? <String>{};
  }





  // MARK NOTIFICATIONS AS READ - Used by the Notification Screen.
  static Future<void> markNotificationsRead(
    Iterable<ScheduledTrip> trips,
  ) async {

    // Retrieves existing read notification IDs.
    final readIds = await loadReadNotificationIds();



    // Adds the IDs of newly read notifications.
    readIds.addAll(trips.map((trip) => trip.id));



    // Saves the updated read notification IDs.
    await _storage.setStringList(
      await _readNotificationsKey(),
      readIds.toList(),
    );
  }





  // ADD SCHEDULED TRIP - Used by the Schedule Trip popup.
  static Future<void> add(ScheduledTrip trip) async {

    // Retrieves existing scheduled trips.
    final trips = await load();



    // Adds the new scheduled trip.
    trips.add(
      ScheduledTrip(
        id: trip.id.isEmpty ? createId() : trip.id,
        destination: trip.destination,
        location: trip.location,
        dateTime: trip.dateTime,
        createdAt: trip.createdAt ?? DateTime.now(),
      ),
    );



    // Saves the updated trip list.
    await _save(trips);
  }





  // UPDATE SCHEDULED TRIP - Used by the Edit Scheduled Trip Screen.
  static Future<void> update(ScheduledTrip updatedTrip) async {

    // FIND TRIP - Searches for the trip using its ID.
    final trips = await load();
    final index = trips.indexWhere((trip) => trip.id == updatedTrip.id);



    // TRIP VALIDATION - Checks if the scheduled trip still exists.
    if (index == -1) {
      throw StateError('The scheduled trip no longer exists.');
    }



    // UPDATE TRIP INFORMATION
    trips[index] = ScheduledTrip(
      id: updatedTrip.id,
      destination: updatedTrip.destination,
      location: updatedTrip.location,
      dateTime: updatedTrip.dateTime,
      createdAt: updatedTrip.createdAt ?? trips[index].createdAt,
    );



    // SAVE CHANGES AND RESET NOTIFICATION STATUS
    await _save(trips);
    await _clearReadNotificationId(updatedTrip.id);
  }





  // DELETE SCHEDULED TRIP - Used by the Planner Screen.
  static Future<void> remove(String tripId) async {

    // REMOVE TRIP - Filters out the selected trip using its ID.
    final trips = await load();
    final remaining = trips.where((trip) => trip.id != tripId).toList();



    // TRIP VALIDATION - Checks if the trip exists.
    if (remaining.length == trips.length) {
      throw StateError('The scheduled trip no longer exists.');
    }



    // SAVE REMAINING TRIPS AND CLEAR NOTIFICATION STATUS
    await _save(remaining);
    await _clearReadNotificationId(tripId);
  }





  // CLEAR READ NOTIFICATION - Removes the trip's read notification ID.
  static Future<void> _clearReadNotificationId(String tripId) async {
    final readIds = await loadReadNotificationIds();
    if (!readIds.remove(tripId)) return;



    // Saves the updated notification IDs.
    await _storage.setStringList(
      await _readNotificationsKey(),
      readIds.toList(),
    );
  }





  // SAVE SCHEDULED TRIPS - Stores the trip list in local storage.
  static Future<void> _save(List<ScheduledTrip> trips) async {

    // SORT TRIPS - Arranges trips by date and time.
    trips.sort((a, b) => a.dateTime.compareTo(b.dateTime));



    // JSON ENCODING AND LOCAL STORAGE
    await _storage.setString(
      await _storageKey(),
      jsonEncode(trips.map((item) => item.toJson()).toList()),
    );
  }





  // LOAD VISITED PLACES - Used by the Profile Screen.
  static Future<List<VisitedPlace>> loadVisited() async {

    // RETRIEVE SAVED VISITED PLACES
    final saved = await _storage.getString(await _visitedKey());
    if (saved == null || saved.isEmpty) return [];



    // JSON DECODING - Converts saved information into visited places.
    final decoded = jsonDecode(saved) as List<dynamic>;
    final places =
        decoded
            .map((item) => VisitedPlace.fromJson(item as Map<String, dynamic>))
            .toList();



    // SORT VISITED PLACES - Displays the most recently visited places first.
    places.sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
    return places;
  }





  // MARK TRIP AS VISITED - Used by the Planner Screen.
  static Future<void> markVisited(ScheduledTrip trip) async {

    // Retrieves existing visited places.
    final visited = await loadVisited();



    // DUPLICATE CHECK - Keeps only one record for each destination.
    visited.removeWhere((place) => place.destination == trip.destination);



    // ADD VISITED PLACE - Records the destination and current visit date.
    visited.add(
      VisitedPlace(
        destination: trip.destination,
        location: trip.location,
        visitedAt: DateTime.now(),
      ),
    );



    // SAVE VISITED PLACE - Stores the updated visited places list.
    await _storage.setString(
      await _visitedKey(),
      jsonEncode(visited.map((item) => item.toJson()).toList()),
    );



    // REMOVE COMPLETED TRIP - Removes the visited trip from the Planner.
    await remove(trip.id);
  }
}