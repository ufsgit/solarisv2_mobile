import 'package:flutter/material.dart';
import 'company_code/company_code_page.dart';
import 'services/token_storage.dart';
import 'theme/app_theme.dart';
import 'theme/responsive.dart';
import 'bottom_navigation_slider/bottom_nav.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final token = await TokenStorage.instance.getToken();
  final hasToken = token != null && token.isNotEmpty;
  runApp(MyApp(isLoggedIn: hasToken));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.isLoggedIn});

  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Solaris',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        Responsive.init(context);
        return child ?? const SizedBox.shrink();
      },
      home: isLoggedIn ? const AppShell() : const CompanyCodePage(),
    );
  }
}
