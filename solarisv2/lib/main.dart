import 'package:flutter/material.dart';
import 'company_code/company_code_page.dart';
import 'theme/app_theme.dart';
import 'theme/responsive.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
      home: const CompanyCodePage(),
    );
  }
}
