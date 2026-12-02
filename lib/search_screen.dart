// IMPORTS
import 'package:flutter/material.dart';

import 'responsive_text.dart';
import 'schedule_trip_screen.dart';
import 'scheduled_trip.dart';



// SEARCH SCREEN AND SEARCH RESULTS
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}



class _SearchScreenState extends State<SearchScreen> {

  // THEME COLORS
  static const _green = Color(0xFF406735);
  static const _navColor = Color(0xFF81869D);



  // DESTINATION CATEGORIES - Available categories for filtering.
  static const _categories = [
    'Historical Sites',
    'Food & Drinks',
    'Nature Parks',
    'Leisure',
  ];



  // STATE MANAGEMENT - Stores search input, filters, and results.
  final _searchController = TextEditingController();
  Set<String> _selectedCategories = {};
  List<_Place> _results = [];
  bool _hasSearched = false;
  String _emptyResultsMessage = 'No places found in Mandurriao.';





  // DESTINATION DATA - Stores the available places in Mandurriao.
  static const _places = <_Place>[

    // ILOMOCA - Historical Sites
    _Place(
      name: 'ILOMOCA',
      category: 'Historical Sites',
      location: 'Casa de Emperador, Festive Walk Parade, Mandurriao',
      hours: 'Tue–Sun, 10 AM–6 PM',
      description:
          'A contemporary art museum featuring local and global works.',
      icon: Icons.museum_outlined,
      imageAsset: 'assets/images/search-ilomoca.jpg',
    ),



    // THE GRANARY - Food & Drinks
    _Place(
      name: 'The Granary',
      category: 'Food & Drinks',
      location: 'Iloilo Business Park, Mandurriao',
      hours: 'Hours may vary',
      description: 'Enjoy a meal at this dining destination in Iloilo.',
      icon: Icons.restaurant_outlined,
      imageAsset: 'assets/images/search-granary.jpg',
    ),



    // ILOILO RIVER ESPLANADE - Nature Parks
    _Place(
      name: 'Iloilo River Esplanade',
      category: 'Nature Parks',
      location: 'Diversion Road, Mandurriao',
      hours: 'Open daily',
      description: 'Take a relaxing walk along Iloilo River.',
      icon: Icons.park_outlined,
      imageAsset: 'assets/images/search-esplanade.jpg',
    ),



    // FESTIVE WALK MALL - Leisure
    _Place(
      name: 'Festive Walk Mall',
      category: 'Leisure',
      location: 'Iloilo Business Park, Mandurriao',
      hours: 'Hours may vary',
      description: 'Explore shops, dining, and entertainment in one place.',
      icon: Icons.local_activity_outlined,
      imageAsset: 'assets/images/search-festive.jpg',
    ),
  ];





  // DISPOSE - Releases the search controller when the screen closes.
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }



  // FEEDBACK MESSAGE - Displays messages through a SnackBar.
  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }





  // SCHEDULE TRIP - Opens the Schedule Trip popup.
  Future<void> _scheduleTrip(_Place place) async {
    await showDialog<ScheduledTrip>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => ScheduleTripScreen(
            destination: place.name,
            location: place.location,
            asDialog: true,
          ),
    );
  }





  // FILTER FUNCTION - Allows users to select destination categories.
  Future<void> _openFilters() async {

    // Retrieves the currently selected categories.
    final selected = Set<String>.of(_selectedCategories);



    // FILTER POPUP
    final result = await showDialog<Set<String>>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => Dialog(
                  insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 330),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // FILTER TITLE
                          const Text(
                            'Filter',
                            style: TextStyle(
                              color: _green,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),



                          // FILTER DESCRIPTION
                          const Text(
                            'Find the perfect spot for your trip.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF686868),
                            ),
                          ),
                          const SizedBox(height: 12),



                          // CATEGORY CHECKBOXES
                          for (final category in _categories)
                            CheckboxListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              visualDensity: const VisualDensity(
                                horizontal: -4,
                                vertical: -3,
                              ),
                              activeColor: _green,
                              title: Text(
                                category,
                                style: const TextStyle(fontSize: 13),
                              ),
                              value: selected.contains(category),



                              // CATEGORY SELECTION - Adds or removes filters.
                              onChanged: (checked) {
                                setDialogState(() {
                                  if (checked == true) {
                                    selected.add(category);
                                  } else {
                                    selected.remove(category);
                                  }
                                });
                              },
                            ),
                          const SizedBox(height: 8),



                          // SAVE FILTER BUTTON
                          Center(
                            child: ElevatedButton(
                              onPressed:
                                  () => Navigator.of(context).pop(selected),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF55995C),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(88, 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                elevation: 0,
                              ),
                              child: const Text('Save'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
    );





    // APPLY FILTERS - Updates the selected categories.
    if (result == null || !mounted) return;
    setState(() {
      _selectedCategories = result;
      if (_searchController.text.trim().isEmpty) {
        _hasSearched = false;
        _results = [];
      }
    });



    // REFRESH SEARCH RESULTS
    if (_searchController.text.trim().isNotEmpty) _search();
  }





  // SEARCH FUNCTION - Finds destinations based on location and filters.
  void _search() {

    // SEARCH INPUT - Retrieves and normalizes the entered location.
    FocusScope.of(context).unfocus();
    final query = _searchController.text.trim().toLowerCase();



    // EMPTY INPUT VALIDATION
    if (query.isEmpty) {
      _showMessage('Search a city or area.');
      return;
    }



    // LOCATION VALIDATION - Only Mandurriao is currently available.
    if (query != 'mandurriao') {

      // INCORRECT SPELLING CHECK
      if (query.startsWith('mandu')) {
        setState(() {
          _hasSearched = false;
          _results = [];
        });
        _showMessage('Enter the correct area name: Mandurriao.');



      // UNSUPPORTED LOCATION
      } else {
        setState(() {
          _hasSearched = true;
          _results = [];
          _emptyResultsMessage =
              'No places found for ${_searchController.text.trim()}. '
              'Only Mandurriao is currently available.';
        });
      }
      return;
    }





    // FILTER SEARCH RESULTS - Displays places matching selected categories.
    setState(() {
      _hasSearched = true;
      _emptyResultsMessage = 'No places found in Mandurriao.';
      _results =
          _places
              .where(
                (place) =>
                    _selectedCategories.isEmpty ||
                    _selectedCategories.contains(place.category),
              )
              .toList();
    });
  }





  // USER INTERFACE - SEARCH SCREEN AND SEARCH RESULTS


  // HEADER - Displays the Search title image.
  Widget _buildHeader() {
    return Container(
      height: 84,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x29000000),
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),



      // SEARCH TITLE IMAGE
      child: Center(
        child: Image.asset(
          'assets/images/search.png',
          width: 135,
          height: 35,
          fit: BoxFit.contain,
          semanticLabel: 'IloiloPlanner logo',
        ),
      ),
    );
  }





  // INITIAL SEARCH STATE - Displays before the user searches.
  Widget _buildEmptyState() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        // SEARCH ILLUSTRATION
        Image.asset(
          'assets/images/search-icon.png',
          width: 58,
          height: 58,
          fit: BoxFit.contain,
          semanticLabel: 'Search destinations',
        ),
        const SizedBox(width: 14),



        // SEARCH INSTRUCTIONS
        const Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // WELCOME MESSAGE
              Text(
                'Start Exploring!',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202020),
                ),
              ),
              SizedBox(height: 3),



              // SEARCH DESCRIPTION
              Text(
                'Search for tourist spot in Iloilo\n'
                'or use filters to discover places.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2F2F2F),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }





  // DESTINATION CARD - Displays each matching tourist destination.
  Widget _buildPlaceCard(_Place place) {

    // CARD DESIGN
    return Container(
      margin: const EdgeInsets.only(top: 14, bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFB8BAC7)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [



          // DESTINATION IMAGE
          if (place.imageAsset case final imageAsset?)
            Image.asset(
              imageAsset,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: place.name,
            )



          // DEFAULT DESTINATION ICON - Used when no image is available.
          else
            Container(
              height: 150,
              width: double.infinity,
              color: const Color(0xFFEAF3E6),
              child: Icon(place.icon, size: 56, color: _green),
            ),



          // DESTINATION INFORMATION
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [

                    // DESTINATION NAME
                    Expanded(
                      child: ResponsiveText(
                        place.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),



                    // CATEGORY BADGE
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1687D9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ResponsiveText(
                        place.category == 'Historical Sites'
                            ? 'HISTORICAL'
                            : place.category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),



                // DESTINATION LOCATION
                _placeDetail(Icons.location_on_outlined, place.location),
                const SizedBox(height: 4),



                // OPENING HOURS
                _placeDetail(Icons.schedule, place.hours),
                const SizedBox(height: 8),



                // DESTINATION DESCRIPTION
                Center(
                  child: Text(
                    '“${place.description}”',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 10, height: 1.3),
                  ),
                ),
                const SizedBox(height: 12),



                // SCHEDULE TRIP BUTTON - Opens the scheduling popup.
                SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: ElevatedButton(
                    onPressed: () => _scheduleTrip(place),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF55995C),
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: const Text(
                      'Schedule Trip',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }





  // PLACE DETAIL DESIGN - Displays an icon with destination information.
  Widget _placeDetail(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: _green),
        const SizedBox(width: 5),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 10, height: 1.25)),
        ),
      ],
    );
  }





  // MAIN SEARCH SCREEN LAYOUT

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // SCREEN BACKGROUND
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: const Color(0xFFF5F5F5),



                // SCROLLABLE SCREEN CONTENT
                child: CustomScrollView(
                  slivers: [

                    // SEARCH HEADER
                    SliverToBoxAdapter(child: _buildHeader()),





                    // SEARCH BAR
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 430),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                            child: Row(
                              children: [
                                Expanded(

                                  // SEARCH INPUT FIELD
                                  child: TextField(
                                    controller: _searchController,
                                    textInputAction: TextInputAction.search,
                                    onSubmitted: (_) => _search(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF4F4F4F),
                                    ),



                                    // SEARCH FIELD DESIGN
                                    decoration: InputDecoration(
                                      hintText: 'Enter Iloilo location',
                                      hintStyle: const TextStyle(
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                        color: Color(0xFF777777),
                                      ),
                                      isDense: true,
                                      filled: true,
                                      fillColor: Colors.white,



                                      // FILTER BUTTON - Opens the filter popup.
                                      prefixIcon: IconButton(
                                        tooltip: 'Choose filters',
                                        onPressed: _openFilters,
                                        icon: const Icon(
                                          Icons.tune,
                                          size: 20,
                                          color: Color(0xFF7D8792),
                                        ),
                                      ),



                                      // SEARCH BUTTON - Performs the search.
                                      suffixIcon: IconButton(
                                        tooltip: 'Search',
                                        onPressed: _search,
                                        icon: const Icon(
                                          Icons.search,
                                          size: 22,
                                          color: Color(0xFF777777),
                                        ),
                                      ),



                                      // SEARCH FIELD PADDING
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 16,
                                          ),



                                      // DEFAULT SEARCH FIELD BORDER
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFB8BAC7),
                                        ),
                                      ),



                                      // FOCUSED SEARCH FIELD BORDER
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: const BorderSide(
                                          color: _green,
                                          width: 1.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),





                    // SELECTED FILTERS - Displays the selected category chips.
                    if (_selectedCategories.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 430),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Wrap(
                                  spacing: 5,
                                  runSpacing: 5,



                                  // CATEGORY CHIP DESIGN
                                  children:
                                      _selectedCategories
                                          .map(
                                            (category) => Chip(
                                              label: Text(category),
                                              labelStyle: const TextStyle(
                                                fontSize: 9,
                                                color: Colors.white,
                                              ),
                                              backgroundColor: _green,
                                              visualDensity:
                                                  VisualDensity.compact,
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              padding: EdgeInsets.zero,
                                              side: BorderSide.none,
                                            ),
                                          )
                                          .toList(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),





                    // INITIAL SEARCH SCREEN - Displays before searching.
                    if (!_hasSearched)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 430),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: Container(
                                width: double.infinity,
                                constraints: const BoxConstraints(
                                  minHeight: 104,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),



                                // INITIAL SEARCH CARD DESIGN
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0F0F0),
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x12000000),
                                      blurRadius: 5,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),



                                // SEARCH INSTRUCTIONS
                                child: _buildEmptyState(),
                              ),
                            ),
                          ),
                        ),
                      )





                    // NO SEARCH RESULTS - Displays when no places are found.
                    else if (_results.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 430),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                _emptyResultsMessage,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Color(0xFF686868)),
                              ),
                            ),
                          ),
                        ),
                      )





                    // USER INTERFACE - SEARCH RESULTS SCREEN
                    else ...[



                      // SEARCH RESULTS HEADING
                      SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 430),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                              child: SizedBox(
                                width: double.infinity,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [

                                    // RESULTS TITLE
                                    ResponsiveText(
                                      'Results',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: _green,
                                      ),
                                    ),



                                    // RESULTS COUNT - Displays the number of matching places.
                                    ResponsiveText(
                                      '${_results.length} matching ${_results.length == 1 ? 'place' : 'places'} found',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF686868),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),





                      // SEARCH RESULTS LIST - Displays matching destination cards.
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 430),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  12,
                                ),



                                // DESTINATION CARD
                                child: _buildPlaceCard(_results[index]),
                              ),
                            ),
                          ),



                          // TOTAL NUMBER OF RESULTS
                          childCount: _results.length,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),





      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,



        // SCREEN NAVIGATION - Opens the selected screen.
        onTap: (index) {
          if (index == 1) return;
          const routes = ['/home', '/search', '/planner', '/profile'];
          Navigator.of(context).pushReplacementNamed(routes[index]);
        },



        // NAVIGATION BAR DESIGN
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        selectedItemColor: _green,
        unselectedItemColor: _navColor,
        showSelectedLabels: false,
        showUnselectedLabels: false,



        // NAVIGATION ICONS
        items: const [

          // HOME ICON
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),



          // SEARCH ICON
          BottomNavigationBarItem(
            icon: Icon(Icons.travel_explore),
            label: 'Search',
          ),



          // MY PLANNER ICON
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'My Planner',
          ),



          // PROFILE ICON
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_outlined),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}





// PLACE DATA MODEL - Defines the information for each destination.
class _Place {
  const _Place({
    required this.name,
    required this.category,
    required this.location,
    required this.hours,
    required this.description,
    required this.icon,
    this.imageAsset,
  });



  // DESTINATION INFORMATION
  final String name;
  final String category;
  final String location;
  final String hours;
  final String description;
  final IconData icon;
  final String? imageAsset;
}