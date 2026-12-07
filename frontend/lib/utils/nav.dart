import 'package:flutter/material.dart';
import 'package:frontend/pages/login_page.dart';
import 'package:frontend/pages/main_app_page.dart';
import 'package:frontend/utils/api.dart';

/// Replace the whole stack with the login screen (logout / expired session).
void goToLogin(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginPage()),
    (route) => false,
  );
}

/// Replace the whole stack with the main tabbed screen.
void goToMain(BuildContext context, {int tab = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => MainAppPage(tabIndex: tab)),
    (route) => false,
  );
}

/// Shared error handling for screens: an expired session goes back to the
/// login screen, anything else is shown to the user (instead of silently
/// logging them out like before).
void handleApiError(BuildContext context, Object error) {
  if (!context.mounted) return;
  if (error is ApiException && error.unauthorized) {
    goToLogin(context);
    return;
  }
  final message = error is ApiException ? error.message : error.toString();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
