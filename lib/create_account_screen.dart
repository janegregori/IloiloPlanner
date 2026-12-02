import 'package:flutter/material.dart';
import 'local_auth.dart';



// CREATE ACCOUNT SCREEN
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}



class _CreateAccountScreenState extends State<CreateAccountScreen> {

  // SCREEN LOGIC AND FUNCTIONALITY


  // STATE MANAGEMENT - Stores user inputs and saving status.
  final _formKey = GlobalKey<FormState>();

  String _email = '';
  String _username = '';
  String _password = '';
  bool _isSaving = false;



  // INPUT FIELD STYLE - Defines the design of the text fields.
  InputDecoration _fieldStyle(String hint) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(7),
      borderSide: BorderSide.none,
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF707070),
        fontSize: 13,
        fontStyle: FontStyle.italic,
      ),
      filled: true,
      fillColor: const Color(0xFFEDEDED),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: Color(0xFF55995C)),
      ),
    );
  }



  // FEEDBACK MESSAGE - Displays error messages.
  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }



  // ACCOUNT REGISTRATION
  Future<void> _signUp() async {

    // FORM VALIDATION - Checks if the inputs are valid.
    if (_isSaving || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);


    try {

      // LOCAL AUTHENTICATION - Registers the account through LocalAuth.
      final created = await LocalAuth.register(
        email: _email,
        username: _username,
        password: _password,
      );

      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;



      // REGISTRATION RESULT - Returns to Login if successful.
      if (created) {
        Navigator.of(context).pop(true);
      } else {
        _showMessage('This email already has an account.');
      }


    } catch (_) {

      // ERROR HANDLING - Displays a message if registration fails.
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        _showMessage('Could not save the account. Please try again.');
      }


    } finally {

      // SAVING STATUS - Resets the registration status.
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }





  // USER INTERFACE - CREATE ACCOUNT SCREEN

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // SCREEN BACKGROUND
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [


            // RESPONSIVE LAYOUT - Adjusts to the screen size.
            LayoutBuilder(
              builder: (context, constraints) {
                final height = constraints.maxHeight;
                final layoutWidth =
                    constraints.maxWidth.clamp(0.0, 360.0).toDouble();

                return SingleChildScrollView(
                  child: Center(
                    child: SizedBox(
                      width: layoutWidth,
                      child: Column(
                        children: [

                          SizedBox(height: height * 0.19),



                          // APPLICATION LOGO
                          Image.asset(
                            'assets/images/logo.png',
                            width: 64,
                            height: 64,
                            fit: BoxFit.contain,
                            semanticLabel: 'IloiloPlanner logo',
                          ),

                          const SizedBox(height: 24),



                          // WELCOME TEXT
                          const Text(
                            'Welcome to',
                            style: TextStyle(
                              color: Color(0xFF34883E),
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),



                          // APPLICATION NAME IMAGE
                          Image.asset(
                            'assets/images/iloilo_planner_text.png',
                            width: 176,
                            height: 52,
                            fit: BoxFit.contain,
                            semanticLabel: 'IloiloPlanner',
                          ),
                          SizedBox(height: height * 0.06),




                          // REGISTRATION FORM
                          Form(
                            key: _formKey,
                            child: SizedBox(
                              width: layoutWidth * 0.68,
                              child: Column(
                                children: [


                                  // EMAIL INPUT FIELD
                                  TextFormField(
                                    enabled: !_isSaving,
                                    decoration: _fieldStyle('Email'),
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    autocorrect: false,
                                    onChanged: (value) => _email = value,


                                    // EMAIL VALIDATION - Checks email format.
                                    validator: (value) {
                                      final email = value?.trim() ?? '';
                                      if (email.isEmpty) {
                                        return 'Enter your email.';
                                      }

                                      final pattern = RegExp(
                                        r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                      );
                                      if (!pattern.hasMatch(email)) {
                                        return 'Enter a valid email address.';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),




                                  // USERNAME INPUT FIELD
                                  TextFormField(
                                    enabled: !_isSaving,
                                    decoration: _fieldStyle('Username'),
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.newUsername,
                                    ],
                                    autocorrect: false,
                                    onChanged: (value) => _username = value,


                                    // USERNAME VALIDATION - Checks empty input.
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Enter a username.';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),




                                  // PASSWORD INPUT FIELD
                                  TextFormField(
                                    enabled: !_isSaving,
                                    decoration: _fieldStyle('Password'),
                                    obscureText: true,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    textInputAction: TextInputAction.done,
                                    onChanged: (value) => _password = value,
                                    onFieldSubmitted: (_) => _signUp(),


                                    // PASSWORD VALIDATION - Checks empty input.
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Enter a password.';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 34),




                                  // SIGN UP BUTTON - Calls the registration method.
                                  ElevatedButton(
                                    onPressed: _isSaving ? null : _signUp,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF55995C),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      minimumSize: const Size(86, 36),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                    ),


                                    // BUTTON TEXT AND SAVING STATUS
                                    child: Text(
                                      _isSaving ? 'Saving...' : 'Sign up',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),




            // BACK BUTTON - Returns to Login Screen.
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                tooltip: 'Back to login',
                icon: const Icon(Icons.arrow_back, color: Color(0xFF34883E)),
                onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}