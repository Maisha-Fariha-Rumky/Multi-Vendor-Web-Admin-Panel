import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:maisha_multi_web_admin/views/screens/main_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
//supabase setup
await Supabase.initialize(
    url: 'https://pdrgtbjivpvdrjscagqn.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBkcmd0YmppdnB2ZHJqc2NhZ3FuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDg4MDc5OTMsImV4cCI6MjA2NDM4Mzk5M30.oYHCwl-IGAgQOduyYw2P8-HruXQkPVQ4Qg3VSn8C7Sc'
);
WidgetsFlutterBinding.ensureInitialized();

await Firebase.initializeApp(
  options: kIsWeb || Platform.isAndroid? FirebaseOptions(
      apiKey: "AIzaSyAE7WC1opm_0wDTJr2lN2_-YAPZZieKpA4",
      appId: "1:298397708938:web:2bd2ea58f2bfc172373373",
      messagingSenderId: "298397708938",
      projectId: "maishamultistore",
  ) : null
);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: MainScreen(),
      builder: EasyLoading.init(),
    );
  }
}

