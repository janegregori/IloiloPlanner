// IMPORTS
import 'package:flutter/material.dart';

import 'responsive_text.dart';
import 'schedule_trip_screen.dart';
import 'scheduled_trip.dart';



// PLANNER SCREEN
class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}



class _PlannerScreenState extends State<PlannerScreen> {

  // THEME COLORS
  static const _green = Color(0xFF406735);
  static const _buttonGreen = Color(0xFF55995C);
  static const _muted = Color(0xFF777777);



  // STATE MANAGEMENT - Stores scheduled trips and loading status.
  List<ScheduledTrip> _trips = [];
  bool _isLoading = true;



  // INITIALIZATION - Loads scheduled trips when the screen opens.
  @override
  void initState() {
    super.initState();
    _loadTrips();
  }



  // LOAD TRIPS - Retrieves scheduled trips from local storage.
  Future<void> _loadTrips() async {
    try {
      final trips = await ScheduledTripStore.load();
      if (!mounted) return;

      setState(() {
        _trips = trips;
        _isLoading = false;
      });

    } catch (error) {

      // ERROR HANDLING
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('Could not load scheduled trips: $error');
    }
  }



  // FEEDBACK MESSAGE - Displays success and error messages.
  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }





  // EDIT TRIP - Opens the Edit Scheduled Trip Screen.
  Future<void> _editTrip(ScheduledTrip trip) async {

    // Passes the existing trip information to ScheduleTripScreen.
    final result = await Navigator.of(context).push<Object>(
      MaterialPageRoute<Object>(
        builder:
            (context) => ScheduleTripScreen(
              destination: trip.destination,
              location: trip.location,
              existingTrip: trip,
            ),
      ),
    );



    // Refreshes the trips after editing or handles navigation.
    if (!mounted || result == null) return;
    if (result is ScheduledTrip) {
      await _loadTrips();
    } else if (result is int) {
      Navigator.of(context).pop(result);
    }
  }





  // DELETE TRIP - Removes a scheduled trip.
  Future<void> _deleteTrip(ScheduledTrip trip) async {

    // DELETE CONFIRMATION DIALOG
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFC6D5C4)),
            ),



            // DIALOG TITLE
            title: const Text(
              'Delete scheduled trip?',
              style: TextStyle(color: _green, fontWeight: FontWeight.bold),
            ),



            // CONFIRMATION MESSAGE
            content: Text(
              'Remove ${trip.destination} from your planner?',
              style: const TextStyle(color: Color(0xFF404040)),
            ),



            actions: [

              // CANCEL BUTTON - Cancels the deletion.
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),



              // DELETE BUTTON - Confirms the deletion.
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB64040),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
    );



    // DELETE CONFIRMATION CHECK
    if (shouldDelete != true) return;

    try {

      // REMOVE TRIP - Deletes the trip from local storage.
      await ScheduledTripStore.remove(trip.id);
      await _loadTrips();
      if (mounted) _showMessage('${trip.destination} was removed.');

    } catch (error) {

      // ERROR HANDLING
      if (mounted) _showMessage('Could not delete the trip: $error');
    }
  }





  // MARK AS VISITED - Records the destination as visited.
  Future<void> _markVisited(ScheduledTrip trip) async {
    try {
      await ScheduledTripStore.markVisited(trip);
      await _loadTrips();
      if (mounted) _showMessage('${trip.destination} marked as visited.');

    } catch (error) {

      // ERROR HANDLING
      if (mounted) _showMessage('Could not update the trip: $error');
    }
  }





  // USER INTERFACE - PLANNER SCREEN


  // HEADER - Displays the Planner title image.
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



      // PLANNER TITLE IMAGE
      child: Center(
        child: Image.asset(
          'assets/images/planner.png',
          width: 135,
          height: 35,
          fit: BoxFit.contain,
          semanticLabel: 'Planner',
        ),
      ),
    );
  }





  // TRIP HEADING - Displays the section title and total trips.
  Widget _buildTripHeading() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 8),
      child: Row(
        children: [

          // CALENDAR ICON
          const Icon(Icons.calendar_month_outlined, color: _green, size: 24),
          const SizedBox(width: 8),



          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // PLANNED TRIPS TITLE
                ResponsiveText(
                  'Your Planned Trips',
                  style: TextStyle(
                    color: _green,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2),



                // SECTION DESCRIPTION
                Text(
                  'Manage your scheduled visits.',
                  style: TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
          ),



          // TOTAL TRIP COUNT - Displays the number of scheduled trips.
          Text(
            _trips.length.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: _green,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }





  // SCHEDULED TRIP CARD - Displays each trip and its details.
  Widget _buildTripCard(ScheduledTrip trip, int index) {

    // DATE AND TIME FORMATTING
    final labels = MaterialLocalizations.of(context);
    final date = labels.formatShortDate(trip.dateTime);
    final time = TimeOfDay.fromDateTime(trip.dateTime).format(context);



    // TRIP CARD DESIGN
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E2D6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 168),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [


              // TRIP INFORMATION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [

                        // TRIP NUMBER
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: _green,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),



                        // DESTINATION NAME
                        Expanded(
                          child: ResponsiveText(
                            trip.destination,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),



                    // SCHEDULED DATE
                    _detail(
                      Icons.calendar_today_outlined,
                      date,
                      fitOnOneLine: true,
                    ),
                    const SizedBox(height: 7),



                    // SCHEDULED TIME
                    _detail(
                      Icons.access_time,
                      time,
                      fitOnOneLine: true,
                    ),
                    const SizedBox(height: 7),



                    // DESTINATION LOCATION
                    _detail(Icons.location_on_outlined, trip.location),
                  ],
                ),
              ),



              // VERTICAL DIVIDER
              const SizedBox(width: 10),
              Container(width: 1, height: 120, color: const Color(0xFFEAEFE8)),
              const SizedBox(width: 8),



              // TRIP ACTION BUTTONS
              SizedBox(
                width: 68,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [

                    // VISITED BUTTON - Marks the trip as visited.
                    _action(
                      icon: Icons.check_circle_outline,
                      label: 'Visited',
                      color: _green,
                      backgroundColor: const Color(0xFFEAF3E6),
                      onPressed: () => _markVisited(trip),
                    ),



                    // DELETE BUTTON - Removes the scheduled trip.
                    _action(
                      icon: Icons.close,
                      label: 'Delete',
                      color: const Color(0xFFD94A4A),
                      backgroundColor: const Color(0xFFFCEEEE),
                      onPressed: () => _deleteTrip(trip),
                    ),



                    // EDIT BUTTON - Opens the Edit Scheduled Trip Screen.
                    _action(
                      icon: Icons.edit_note,
                      label: 'Edit',
                      color: const Color(0xFF1687D9),
                      backgroundColor: const Color(0xFFEAF4FB),
                      onPressed: () => _editTrip(trip),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }





  // TRIP DETAIL DESIGN - Displays an icon with trip information.
  Widget _detail(
    IconData icon,
    String text, {
    bool fitOnOneLine = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // DETAIL ICON
        Icon(icon, size: 15, color: _green),
        const SizedBox(width: 7),



        // DETAIL TEXT
        Expanded(
          child:
              fitOnOneLine
                  ? ResponsiveText(
                    text,
                    style: const TextStyle(fontSize: 12, height: 1.2),
                  )
                  : Text(
                    text,
                    style: const TextStyle(fontSize: 12, height: 1.2),
                  ),
        ),
      ],
    );
  }





  // ACTION BUTTON DESIGN - Reusable design for Visited, Delete, and Edit.
  Widget _action({
    required IconData icon,
    required String label,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // ACTION ICON
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 19, color: color),
              ),
              const SizedBox(height: 2),



              // ACTION LABEL
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }





  // PLAN TRIP BUTTON - Opens the Search Screen.
  Widget _buildPlanTripButton() {
    return ElevatedButton.icon(
      onPressed: () => Navigator.of(context).pushReplacementNamed('/search'),
      icon: const Icon(Icons.add, size: 18),
      label: const Text(
        'Plan Trip',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: _buttonGreen,
        foregroundColor: Colors.white,
        minimumSize: const Size(150, 42),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }





  // MAIN PLANNER SCREEN LAYOUT

  @override
  Widget build(BuildContext context) {

    // SORT TRIPS - Arranges scheduled trips by date and time.
    final trips = [..._trips]..sort((a, b) => a.dateTime.compareTo(b.dateTime));



    return Scaffold(

      // SCREEN BACKGROUND
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(

              // SCROLLABLE SCREEN CONTENT
              child: CustomScrollView(
                slivers: [

                  // HEADER
                  SliverToBoxAdapter(child: _buildHeader()),



                  // LOADING INDICATOR - Displays while retrieving trips.
                  if (_isLoading)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(color: _green),
                      ),
                    )



                  else ...[

                    // PLANNED TRIPS HEADING
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 430),
                          child: _buildTripHeading(),
                        ),
                      ),
                    ),



                    // EMPTY PLANNER - Displays when no trips are scheduled.
                    if (trips.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [

                              // NO PLANNED TRIPS MESSAGE
                              const Text(
                                'No planned trips yet.',
                                style: TextStyle(color: _muted),
                              ),
                              const SizedBox(height: 16),



                              // PLAN TRIP BUTTON
                              _buildPlanTripButton(),
                            ],
                          ),
                        ),
                      )




                    // SCHEDULED TRIP LIST - Displays all scheduled trip cards.
                    else
                      SliverPadding(
                        padding: const EdgeInsets.only(top: 20, bottom: 8),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 430,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),



                                  // SCHEDULED TRIP CARD
                                  child: _buildTripCard(trips[index], index),
                                ),
                              ),
                            ),
                            childCount: trips.length,
                          ),
                        ),
                      ),




                    // END OF TRIP LIST
                    if (trips.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 430),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                              child: Column(
                                children: [

                                  // END OF LIST MESSAGE
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 12),
                                    child: Text(
                                      'No more scheduled trips.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: _muted,
                                      ),
                                    ),
                                  ),



                                  // PLAN TRIP BUTTON
                                  _buildPlanTripButton(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),





      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,



        // SCREEN NAVIGATION - Opens the selected screen.
        onTap: (index) {
          if (index == 2) return;
          const routes = ['/home', '/search', '/planner', '/profile'];
          Navigator.of(context).pushReplacementNamed(routes[index]);
        },



        // NAVIGATION BAR DESIGN
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        selectedItemColor: _green,
        unselectedItemColor: const Color(0xFF81869D),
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