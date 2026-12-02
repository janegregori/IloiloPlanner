// IMPORTS
import 'package:flutter/material.dart';

import 'edit_profile_screen.dart';
import 'local_auth.dart';
import 'login_screen.dart';
import 'responsive_text.dart';
import 'scheduled_trip.dart';



// PROFILE SCREEN
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}



class _ProfileScreenState extends State<ProfileScreen> {

  // THEME COLORS
  static const _green = Color(0xFF406735);
  static const _muted = Color(0xFF777777);



  // STATE MANAGEMENT - Stores profile, visited places, and loading status.
  UserProfile? _profile;
  List<VisitedPlace> _visited = [];
  bool _isLoading = true;
  bool _isLoggingOut = false;



  // INITIALIZATION - Loads profile information when the screen opens.
  @override
  void initState() {
    super.initState();
    _load();
  }





  // LOAD PROFILE AND VISITED PLACES
  Future<void> _load() async {
    try {

      // Retrieves profile information from local storage.
      final profile = await LocalAuth.currentProfile();



      // Retrieves the user's visited places.
      final visited = await ScheduledTripStore.loadVisited();
      if (!mounted) return;



      // Updates the displayed information.
      setState(() {
        _profile = profile;
        _visited = visited;
        _isLoading = false;
      });

    } catch (error) {

      // ERROR HANDLING
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('Could not load your profile: $error');
    }
  }



  // FEEDBACK MESSAGE - Displays success and error messages.
  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }





  // EDIT PROFILE - Opens the Edit Profile Screen.
  Future<void> _editProfile() async {

    // Checks if the user's profile exists.
    final profile = _profile;
    if (profile == null) return;



    // Passes the current profile information to Edit Profile.
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => EditProfileScreen(profile: profile),
      ),
    );

    if (!mounted || saved != true) return;



    // Refreshes the profile after successful editing.
    await _load();
    if (mounted) _showMessage('Profile updated.');
  }





  // LOGOUT - Ends the current user session.
  Future<void> _logOut() async {

    // Prevents repeated logout requests.
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);

    try {

      // Removes the saved login session through LocalAuth.
      await LocalAuth.logout();

    } catch (error) {

      // ERROR HANDLING
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      _showMessage('Could not log out: $error');
      return;
    }

    if (!mounted) return;



    // LOGIN NAVIGATION - Returns to Login and clears previous screens.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }





  // USER INTERFACE - PROFILE SCREEN


  // HEADER - Displays the Profile title and options menu.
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
      child: Stack(
        alignment: Alignment.center,
        children: [

          // PROFILE TITLE IMAGE
          Image.asset(
            'assets/images/profile.png',
            width: 135,
            height: 35,
            fit: BoxFit.contain,
            semanticLabel: 'Profile',
          ),



          // PROFILE OPTIONS MENU
          Positioned(
            right: 0,
            child: PopupMenuButton<String>(
              enabled: !_isLoggingOut,
              tooltip: 'Profile options',
              color: const Color(0xFFEAF3E6),



              // LOGOUT ACTION - Calls the logout method.
              onSelected: (value) {
                if (value == 'logout') _logOut();
              },



              // LOGOUT MENU ITEM
              itemBuilder:
                  (context) => const [
                    PopupMenuItem<String>(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, size: 18, color: _green),
                          SizedBox(width: 8),
                          Text('Log out', style: TextStyle(color: _green)),
                        ],
                      ),
                    ),
                  ],
            ),
          ),
        ],
      ),
    );
  }





  // PROFILE AVATAR - Displays the default profile icon.
  Widget _buildAvatar() {
    // Default avatar: no photo upload yet.
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFEAF3E6),
        border: Border.all(color: _green, width: 2),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.person, size: 56, color: _green),
    );
  }





  // USER INFORMATION - Displays the username, email, and bio.
  Widget _buildUserInfo(UserProfile profile) {

    // Checks if the user has a bio.
    final hasBio = profile.bio.isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // PROFILE AVATAR
              _buildAvatar(),
              const SizedBox(width: 16),



              // USER DETAILS
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [

                        // USERNAME
                        Flexible(
                          child: ResponsiveText(
                            profile.username,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),



                        // EDIT PROFILE BUTTON
                        Semantics(
                          button: true,
                          label: 'Edit profile',
                          child: InkWell(
                            onTap: _editProfile,
                            borderRadius: BorderRadius.circular(6),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: Color(0xFF1687D9),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),



                    // USER EMAIL
                    ResponsiveText(
                      profile.email,
                      style: const TextStyle(
                        fontSize: 13,
                        color: _muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),



        // USER BIO - Displays the bio or a default message.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            hasBio ? profile.bio : 'No bio yet. Tap the edit icon to add one.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: hasBio ? const Color(0xFF404040) : _muted,
              fontStyle: hasBio ? FontStyle.normal : FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }





  // VISITED PLACES HEADING - Displays the title and total visited places.
  Widget _buildVisitedHeading() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: const Color(0xFFF7F7F7),
      child: Row(
        children: [

          // VISITED PLACES TITLE
          const Expanded(
            child: Text(
              "All the places you've visited",
              style: TextStyle(fontSize: 12, color: Color(0xFF404040)),
            ),
          ),



          // VISITED PLACES COUNT
          Text(
            _visited.length.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: _green,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }





  // VISITED PLACES GRID - Displays visited destinations in two columns.
  Widget _buildVisitedGrid() {

    // EMPTY VISITED PLACES MESSAGE
    if (_visited.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(24, 40, 24, 24),
        child: Text(
          'No visited places yet.\nMark a trip as Visited in My Planner.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _muted, height: 1.4),
        ),
      );
    }



    // GRID LAYOUT - Arranges visited place cards into two columns.
    const columns = 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
      child: Column(
        children: [
          for (var index = 0; index < _visited.length; index += columns)
            Padding(
              padding: EdgeInsets.only(
                bottom: index + columns < _visited.length ? 12 : 0,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // FIRST VISITED PLACE CARD
                    Expanded(child: _buildVisitedCard(_visited[index])),



                    // SECOND VISITED PLACE CARD
                    if (columns == 2) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child:
                            index + 1 < _visited.length
                                ? _buildVisitedCard(_visited[index + 1])
                                : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }





  // VISITED PLACE CARD - Displays each visited destination.
  Widget _buildVisitedCard(VisitedPlace place) {

    // RESPONSIVE SIZE - Checks if the device has a small screen.
    final isSmallScreen = MediaQuery.sizeOf(context).width < 400;



    // VISITED CARD DESIGN
    return Container(
      constraints: const BoxConstraints(minHeight: 160),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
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
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // DESTINATION NAME
            ResponsiveText(
              place.destination,
              style: TextStyle(
                fontSize: isSmallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isSmallScreen ? 8 : 12),



            // DESTINATION LOCATION
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.place_outlined, color: _green, size: 17),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    place.location,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 10 : 11,
                      color: _muted,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isSmallScreen ? 8 : 10),



            // VISITED DATE
            Row(
              children: [
                const Icon(Icons.event_outlined, color: _green, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: ResponsiveText(
                    'Visited ${MaterialLocalizations.of(context).formatShortDate(place.visitedAt)}',
                    style: TextStyle(
                      fontSize: 10,
                      color: _muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }





  // PROFILE BODY - Displays profile information and visited places.
  Widget _buildBody() {

    // LOADING INDICATOR - Displays while retrieving information.
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _green));
    }



    // SESSION CHECK - Checks if the user's profile exists.
    final profile = _profile;
    if (profile == null) {

      // Displays when the session ended or the account was removed.
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // NOT SIGNED IN MESSAGE
            const Text('You are not signed in.'),
            const SizedBox(height: 12),



            // GO TO LOGIN BUTTON
            ElevatedButton(
              onPressed: _logOut,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF55995C),
                foregroundColor: Colors.white,
              ),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      );
    }





    // PULL TO REFRESH - Reloads profile and visited places.
    return RefreshIndicator(
      color: _green,
      onRefresh: _load,



      // SCROLLABLE PROFILE CONTENT
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [

          // USER INFORMATION SECTION
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: _buildUserInfo(profile),
                ),
              ),
            ),
          ),



          // VISITED PLACES SECTION
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF7F7F7),
                  border: Border(top: BorderSide(color: Color(0xFFE5E5E5))),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x10000000),
                      blurRadius: 6,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Column(
                      children: [_buildVisitedHeading(), _buildVisitedGrid()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }





  // MAIN PROFILE SCREEN LAYOUT

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // SCREEN BACKGROUND
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(

          // PROFILE HEADER AND BODY
          children: [_buildHeader(), Expanded(child: _buildBody())],
        ),
      ),





      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,



        // SCREEN NAVIGATION - Opens the selected screen.
        onTap: (index) {
          if (index == 3) return;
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



          // PLANNER ICON
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Planner',
          ),



          // PROFILE ICON
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}