import 'dart:async';

import 'package:flutter/material.dart';

import 'notification_screen.dart';
import 'responsive_text.dart';
import 'search_screen.dart';
import 'scheduled_trip.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}



class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {

  // THEME COLORS
  static const green = Color(0xFF406735);
  static const buttonGreen = Color(0xFF55965C);
  static const muted = Color(0xFF686868);



  // declares the variables needed to manage the Home Screen 
late DateTime _selectedDate;
late DateTime _visibleMonth;//displayed month

List<ScheduledTrip> _scheduledTrips = []; //collection of scheduled trips

int _notificationCount = 0; //unread notification count

Timer? _reminderRefreshTimer; //reminder refresh timer



  // init_state prepares HomeScreen 
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _selectedDate = DateUtils.dateOnly(DateTime.now()); //setting the current date 
    _visibleMonth = DateTime(_selectedDate.year, _selectedDate.month); //and month

    _scheduleReminderRefresh(); //starting the reminder refresh timer
    _loadScheduledTrips(); //Loads saved trips from local storage and updates the notification count.
  }



  // RESOURCE MANAGEMENT - Removes the observer and cancels the timer.
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reminderRefreshTimer?.cancel();
    super.dispose();
  }



  // APP LIFECYCLE - Refreshes trips when the app is reopened.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _scheduleReminderRefresh();
    _loadScheduledTrips();
  }



  // REMINDER REFRESH - Refreshes reminders at midnight.
  void _scheduleReminderRefresh() {

    _reminderRefreshTimer?.cancel();

    final now = DateTime.now();
    final nextDay = DateTime(now.year, now.month, now.day + 1);

    _reminderRefreshTimer = Timer(nextDay.difference(now), () {
      if (!mounted) return;
      _loadScheduledTrips();
      _scheduleReminderRefresh();

    });
  }



  // TRIP REMINDER CHECK - Identifies trips that need reminders.
  List<ScheduledTrip> _tripsDueForReminder(
    Iterable<ScheduledTrip> trips,
    DateTime now,
  ) {
    final today = DateUtils.dateOnly(now);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);

    return trips.where((trip) {

      // Excludes trips whose scheduled time has passed.
      if (!trip.dateTime.isAfter(now)) return false;
      final tripDay = DateUtils.dateOnly(trip.dateTime);

      // Includes trips scheduled for tomorrow.
      if (DateUtils.isSameDay(tripDay, tomorrow)) return true;

      // Includes today's upcoming trips created before today.
      final createdAt = trip.createdAt;
      return DateUtils.isSameDay(tripDay, today) &&
          createdAt != null &&
          DateUtils.dateOnly(createdAt).isBefore(tripDay);
    }).toList();
  }







  // REMINDER DATE - Sets the reminder date one day before the trip.
  DateTime _reminderCreatedAt(ScheduledTrip trip) {
    final tripDay = DateUtils.dateOnly(trip.dateTime);
    return DateTime(tripDay.year, tripDay.month, tripDay.day - 1);
  }






  // LOAD SCHEDULED TRIPS - Retrieves locally stored trips.
  Future<void> _loadScheduledTrips({DateTime? focusDate}) async {
    try {
      final trips = await ScheduledTripStore.load();
      final readIds = await ScheduledTripStore.loadReadNotificationIds();
      final now = DateTime.now();
      final dueTrips = _tripsDueForReminder(trips, now);
      if (!mounted) return;

      setState(() {
        _scheduledTrips = trips;

        // Counts unread trip reminders.
        _notificationCount =
            dueTrips.where((trip) => !readIds.contains(trip.id)).length;

        // Focuses the calendar on the selected trip date.
        if (focusDate != null) {
          _selectedDate = DateUtils.dateOnly(focusDate);
          _visibleMonth = DateTime(focusDate.year, focusDate.month);
        }
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage('Could not load scheduled trips: $error');
    }
  }



  // CALENDAR MONTH NAVIGATION - Changes the displayed month.
  void _changeMonth(int offset) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + offset,
      );
    });
  }



  // FEEDBACK MESSAGE - Displays error messages.
  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }




  // NOTIFICATION NAVIGATION - Loads reminders and opens Notifications.
  Future<void> _openNotifications() async {
    late final List<TripReminder> reminders;
    try {
      final trips = await ScheduledTripStore.load();
      final readIds = await ScheduledTripStore.loadReadNotificationIds();
      final now = DateTime.now();
      final dueTrips = _tripsDueForReminder(trips, now);


      // Converts scheduled trips into trip reminders.
      reminders =
          dueTrips
              .map(
                (trip) => TripReminder(
                  destination: trip.destination,
                  location: trip.location,
                  tripDate: trip.dateTime,
                  createdAt: _reminderCreatedAt(trip),
                  isUnread: !readIds.contains(trip.id),
                ),
              )
              .toList();

      // Marks notifications as read and resets the count.
      await ScheduledTripStore.markNotificationsRead(dueTrips);
      if (mounted) setState(() => _notificationCount = 0);
    } catch (error) {
      if (mounted) _showMessage('Could not load trip reminders: $error');
      return;
    }


    // Opens the Notification Screen.
    if (!mounted) return;
    final selectedTab = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (context) => NotificationScreen(reminders: reminders),
      ),
    );

    // Handles navigation from the Notification Screen.
    if (!mounted || selectedTab == null) return;
    _onNavigationTap(selectedTab);
  }



  // SEARCH NAVIGATION - Opens Search and refreshes scheduled trips.
  Future<void> _openSearch() async {
    final result = await Navigator.of(context).push<Object>(
      MaterialPageRoute<Object>(builder: (context) => const SearchScreen()),
    );

    if (!mounted) return;

    // Updates the calendar after scheduling a trip.
    if (result is ScheduledTrip) {
      await _loadScheduledTrips(focusDate: result.dateTime);
    } else if (result is SearchNavigationResult) {
      await _loadScheduledTrips(focusDate: result.focusDate);
      if (result.selectedTab != 0 || result.focusDate == null) {
        _onNavigationTap(result.selectedTab);
      }
    } else {
      await _loadScheduledTrips();
      if (result is int) _onNavigationTap(result);
    }
  }



  // BOTTOM NAVIGATION LOGIC - Switches between main screens.
  void _onNavigationTap(int index) {
    switch (index) {
      case 0:
        Navigator.of(context).pushReplacementNamed('/home');
        break;
      case 1:
        Navigator.of(context).pushReplacementNamed('/search');
        break;
      case 2:
        Navigator.of(context).pushReplacementNamed('/planner');
        break;
      case 3:
        Navigator.of(context).pushReplacementNamed('/profile');
        break;
    }
  }





  // USER INTERFACE - HOME SCREEN


  // HEADER - Contains the logo, application name, and notifications.
  Widget _buildHeader() {
    return Container(
      height: 84,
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
      child: Row(
        children: [

          // APPLICATION LOGO
          Image.asset(
            'assets/images/logo.png',
            width: 42,
            height: 42,
            semanticLabel: 'IloiloPlanner logo',
          ),



          // APPLICATION NAME IMAGE
          Expanded(
            child: Center(
              child: Image.asset(
                'assets/images/iloilo_planner_text.png',
                width: 145,
                height: 44,
                fit: BoxFit.contain,
                semanticLabel: 'IloiloPlanner',
              ),
            ),
          ),



          // NOTIFICATION BUTTON - Opens the Notification Screen.
          IconButton(
            tooltip: 'Notifications',
            onPressed: _openNotifications,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: green, width: 1.4),
                  ),
                  child: const Icon(
                    Icons.notifications,
                    color: green,
                    size: 20,
                  ),
                ),



                // NOTIFICATION BADGE - Displays unread reminder count.
                if (_notificationCount > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD32F2F),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _notificationCount > 99 ? '99+' : '$_notificationCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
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





  // TRIP CALENDAR - Displays the monthly calendar.
  Widget _buildCalendar() {
    final labels = MaterialLocalizations.of(context);
    const weekdays = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    // Calculates the calendar days and number of weeks.
    final firstColumn = _visibleMonth.weekday % 7;
    final daysInMonth = DateUtils.getDaysInMonth(
      _visibleMonth.year,
      _visibleMonth.month,
    );
    final weeks = ((firstColumn + daysInMonth) / 7).ceil();



    // CALENDAR CONTAINER
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFC6D5C4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [

          // CALENDAR HEADER
          Row(
            children: [

              // MONTH AND YEAR TEXT
              Expanded(
                child: ResponsiveText(
                  labels.formatMonthYear(_visibleMonth),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),



              // PREVIOUS MONTH BUTTON
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left, color: green),
              ),



              // NEXT MONTH BUTTON
              IconButton(
                tooltip: 'Next month',
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right, color: green),
              ),
            ],
          ),



          // WEEKDAY LABELS - Displays Sunday to Saturday.
          Row(
            children: [
              for (final day in weekdays)
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),



          // CALENDAR DATE GRID - Generates the days of the month.
          for (var week = 0; week < weeks; week++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _buildDay(
                      week * 7 + column - firstColumn + 1,
                      daysInMonth,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }





  // CALENDAR DAY - Builds each selectable calendar date.
  Widget _buildDay(int day, int daysInMonth) {

    // Leaves invalid calendar cells empty.
    if (day < 1 || day > daysInMonth) {
      return const SizedBox(height: 42);
    }



    // Checks past dates, selected dates, and scheduled trips.
    final date = DateTime(_visibleMonth.year, _visibleMonth.month, day);
    final isPast = date.isBefore(DateUtils.dateOnly(DateTime.now()));
    final selected = DateUtils.isSameDay(date, _selectedDate);
    final hasScheduledTrip = _scheduledTrips.any(
      (trip) => DateUtils.isSameDay(trip.dateTime, date),
    );



    // DATE SELECTION - Allows selection of current and future dates.
    return Semantics(
      button: !isPast,
      selected: selected,
      label: MaterialLocalizations.of(context).formatFullDate(date),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: isPast ? null : () => setState(() => _selectedDate = date),
        child: SizedBox(
          height: 42,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                // DATE HIGHLIGHT - Highlights the selected date.
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        selected ? const Color(0xFFEAF3E6) : Colors.transparent,
                  ),


                  // DATE NUMBER
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: isPast ? const Color(0xFFAAAAAA) : Colors.black,
                      fontSize: 16,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),



                // SCHEDULED TRIP INDICATOR - Displays a green dot.
                if (hasScheduledTrip)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: const Color(0xFFD94A4A),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }





  // SCHEDULED TRIP SECTION - Displays trips for the selected date.
  Widget _buildTripSection() {

    // Filters and sorts trips based on the selected date.
    final isToday = DateUtils.isSameDay(_selectedDate, DateTime.now());
    final trips =
        _scheduledTrips
            .where((trip) => DateUtils.isSameDay(trip.dateTime, _selectedDate))
            .toList()
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // TRIP SECTION TITLE
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: ResponsiveText(
            trips.isEmpty
                ? (isToday ? 'Today’s Trip' : 'Trips for Selected Date')
                : 'Scheduled Trips',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: green,
            ),
          ),
        ),
        const SizedBox(height: 12),



        // TRIP SECTION CONTAINER
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 28, 18, 24),
          decoration: BoxDecoration(
            color: const Color(0xFFEEEEEE),
            borderRadius: BorderRadius.circular(7),
            boxShadow: const [
              BoxShadow(
                color: Color(0x16000000),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),



          // EMPTY TRIP SECTION - Displays when no trips are scheduled.
          child:
              trips.isEmpty
                  ? Column(
                    children: [

                      // NO SCHEDULED TRIP MESSAGE
                      ResponsiveText(
                        isToday
                            ? 'No trip scheduled today'
                            : 'No trip scheduled for this date',
                        textAlign: TextAlign.center,
                        alignment: Alignment.center,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 14),



                      // TRIP PLANNING DESCRIPTION
                      const Text(
                        'Choose a place & plan your next trip.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      const SizedBox(height: 16),



                      // PLAN TRIP BUTTON - Opens the Search Screen.
                      SizedBox(
                        width: 216,
                        child: ElevatedButton.icon(
                          onPressed: _openSearch,
                          icon: const Icon(Icons.add, size: 19),
                          label: const Text(
                            'Plan Trip',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonGreen,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 40),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )




                  // SCHEDULED TRIP LIST - Displays existing trips.
                  : Column(
                    children: [
                      for (final trip in trips)

                        // SCHEDULED TRIP CARD
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFC6D5C4)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              // LOCATION ICON
                              const Icon(
                                Icons.place_outlined,
                                color: green,
                                size: 22,
                              ),
                              const SizedBox(width: 10),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [

                                    // DESTINATION NAME
                                    ResponsiveText(
                                      trip.destination,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),



                                    // DESTINATION LOCATION
                                    Text(
                                      trip.location,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: muted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),



                                    // SCHEDULED DATE AND TIME
                                    ResponsiveText(
                                      '${MaterialLocalizations.of(context).formatMediumDate(trip.dateTime)} · '
                                      '${TimeOfDay.fromDateTime(trip.dateTime).format(context)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: green,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),



                      // PLAN ANOTHER TRIP BUTTON
                      SizedBox(
                        width: 216,
                        child: ElevatedButton.icon(
                          onPressed: _openSearch,
                          icon: const Icon(Icons.add, size: 19),
                          label: const Text(
                            'Plan Another Trip',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonGreen,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 40),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
        ),
      ],
    );
  }





  // MAIN HOME SCREEN LAYOUT

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // SCREEN BACKGROUND
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(

              // SCROLLABLE HOME CONTENT
              child: ListView(
                padding: EdgeInsets.zero,
                children: [

                  // HEADER
                  _buildHeader(),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 26, 16, 18),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [

                            // TRIP CALENDAR TITLE
                            const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Text(
                                'Trip Calendar',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: green,
                                ),
                              ),
                            ),
                            const SizedBox(height: 7),



                            // CALENDAR DESCRIPTION
                            const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Text(
                                'View your scheduled trips.',
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                            ),
                            const SizedBox(height: 16),



                            // TRIP CALENDAR
                            _buildCalendar(),
                            const SizedBox(height: 30),



                            // SCHEDULED TRIP SECTION
                            _buildTripSection(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),





      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFB8BAC7))),
        ),
        child: BottomNavigationBar(
          currentIndex: 0,
          onTap: _onNavigationTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: green,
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
      ),
    );
  }
}