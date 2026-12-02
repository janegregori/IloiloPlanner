// IMPORTS
import 'package:flutter/material.dart';


// TRIP REMINDER MODEL - Stores trip reminder information.
class TripReminder {
  final String destination;
  final String location;
  final DateTime tripDate;
  final DateTime createdAt;
  final bool isUnread;

  const TripReminder({
    required this.destination,
    required this.location,
    required this.tripDate,
    required this.createdAt,
    this.isUnread = true,
  });
}



// NOTIFICATION SCREEN
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key, this.reminders = const []});

  // Stores the list of trip reminders.
  final List<TripReminder> reminders;



  // THEME COLORS - Defines the colors used in the screen.
  static const _green = Color(0xFF406735);
  static const _muted = Color(0xFF686868);
  static const _navColor = Color(0xFF81869D);



  // SECTION TITLE - Groups reminders by Today, Yesterday, or date.
  String _sectionTitle(BuildContext context, DateTime date) {
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = DateTime(today.year, today.month, today.day - 1);

    if (DateUtils.isSameDay(date, today)) return 'Today';
    if (DateUtils.isSameDay(date, yesterday)) return 'Yesterday';

    return MaterialLocalizations.of(context).formatMediumDate(date);
  }



  // TIME FORMAT - Displays how long ago the reminder was created.
  String _timeAgo(BuildContext context, DateTime date) {
    final elapsed = DateTime.now().difference(date);

    if (elapsed.inMinutes < 1) return 'Just now';
    if (elapsed.inMinutes < 60) return '${elapsed.inMinutes} min ago';
    if (elapsed.inHours < 24) return '${elapsed.inHours} hr ago';

    return MaterialLocalizations.of(context).formatMediumDate(date);
  }


  // UI: TRIP REMINDER CARD


  // Displays the details of each trip reminder.
  Widget _buildReminderCard(BuildContext context, TripReminder reminder) {

    // Determines the scheduled day and time.
    final labels = MaterialLocalizations.of(context);
    final isToday = DateUtils.isSameDay(reminder.tripDate, DateTime.now());
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final isTomorrow = DateUtils.isSameDay(reminder.tripDate, tomorrow);
    final day =
        isToday
            ? 'today'
            : isTomorrow
            ? 'tomorrow'
            : 'on ${labels.formatMediumDate(reminder.tripDate)}';
    final time = TimeOfDay.fromDateTime(reminder.tripDate).format(context);



    // REMINDER CARD CONTAINER
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F5EB),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // CALENDAR ICON
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFDDEED1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: _green,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),



          // REMINDER DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [

                    // REMINDER TITLE
                    const Expanded(
                      child: Text(
                        'Trip reminder',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),


                    // UNREAD INDICATOR - Shows a green dot.
                    if (reminder.isUnread)
                      Semantics(
                        label: 'Unread',
                        child: const Icon(Icons.circle, size: 8, color: _green),
                      ),
                  ],
                ),
                const SizedBox(height: 4),



                // REMINDER MESSAGE - Displays destination, day, and time.
                Text(
                  'Your visit to ${reminder.destination} is $day at $time.',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 6),



                // DESTINATION LOCATION
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: _muted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        reminder.location,
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),



                // REMINDER TIME AND PLANNER BUTTON
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [

                    // UI: TIME AGO TEXT
                    Text(
                      _timeAgo(context, reminder.createdAt),
                      style: const TextStyle(fontSize: 11, color: _muted),
                    ),


                    // UI: VIEW IN PLANNER BUTTON - Opens My Planner.
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(2),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: _green,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: const Text('View in Planner'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }




  @override
  Widget build(BuildContext context) {

    // SORT REMINDERS - Arranges reminders from newest to oldest.
    final sorted = [...reminders]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(

      backgroundColor: Colors.white,
      body: SafeArea(

        // UI: SCROLLABLE NOTIFICATION CONTENT
        child: CustomScrollView(
          slivers: [

            // HEADER
            SliverAppBar(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              foregroundColor: _green,
              elevation: 0,
              toolbarHeight: 64,
              centerTitle: true,


              // BACK BUTTON - Returns to Home Screen.
              leading: IconButton(
                tooltip: 'Back to Home',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              ),


              //  TITLE
              title: const Text(
                'Notifications',
                style: TextStyle(
                  color: _green,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),


              // BELL ICON
              actions: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Icon(Icons.notifications, color: _green),
                ),
              ],


              // HEADER DIVIDER
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFDDDDDD),
                ),
              ),
            ),



            // Displays when there are no trip reminders.
            if (sorted.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // NO REMINDERS MESSAGE
                          Text(
                            'No trip reminders yet',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: _muted,
                            ),
                          ),
                          SizedBox(height: 6),


                          // EMINDER DESCRIPTION
                          Text(
                            'Trip reminders appear here on the day '
                            'before each scheduled trip.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: _muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )




            // Displays when trip reminders are available.
            else
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [

                          // Loops through the available reminders.
                          for (var i = 0; i < sorted.length; i++) ...[

                            // UI: DATE GROUP HEADER
                            // Groups reminders by their creation date.
                            if (i == 0 ||
                                !DateUtils.isSameDay(
                                  sorted[i].createdAt,
                                  sorted[i - 1].createdAt,
                                ))
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  bottom: 14,
                                ),
                                child: Text(
                                  _sectionTitle(context, sorted[i].createdAt),
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    color: _green,
                                  ),
                                ),
                              ),


                            // TRIP REMINDER CARD
                            _buildReminderCard(context, sorted[i]),
                            const SizedBox(height: 12),
                          ],
                          const SizedBox(height: 32),



                          // CAUGHT UP MESSAGE
                          const Text(
                            'You’re all caught up',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: _muted,
                            ),
                          ),
                          const SizedBox(height: 4),


                          //  END OF REMINDERS MESSAGE
                          const Text(
                            'No more reminders to show.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: _muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),


      // BOTTOM NAVIGATION BAR

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFB8BAC7))),
        ),
        child: BottomNavigationBar(
          currentIndex: 2,

          // NAVIGATION LOGIC - Switches between main screens.
          onTap: (index) {
            const routes = ['/home', '/search', '/planner', '/profile'];
            Navigator.of(context).pushReplacementNamed(routes[index]);
          },

          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: _green,
          unselectedItemColor: _navColor,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: const [

            // UI: HOME NAVIGATION ICON
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),


            // UI: SEARCH NAVIGATION ICON
            BottomNavigationBarItem(
              icon: Icon(Icons.travel_explore),
              label: 'Search',
            ),


            // UI: MY PLANNER NAVIGATION ICON
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'My Planner',
            ),


            // UI: PROFILE NAVIGATION ICON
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