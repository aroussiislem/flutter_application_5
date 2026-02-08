Place your logo image here as 'sunevit_logo.png'.

Recommended steps:
1) Save your logo to:
   assets/images/sunevit_logo.png
2) Ensure the file is included in pubspec.yaml under the 'assets:' section (already added by the tooling).
3) Restart the app (hot restart) to load the asset.

If you prefer using a network image instead, open 'lib/app/modules/auth/views/login_view.dart' and 'register_view.dart' and replace Image.asset(...) with Image.network('https://...').