import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:khatwa/core/design_system/tokens/app_layout.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: AppLayout.designSize,
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, _) => MaterialApp.router(
        
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: AppLayout.maxTextScale,
          child: child!,
        ),
      ),
    );
  }
}
