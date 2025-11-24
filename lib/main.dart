import 'dart:io';

import 'package:appshare/app_group.dart';
import 'package:appshare/file_utils.dart';
import 'package:flutter/material.dart';
import 'package:mime/mime.dart';
// import 'package:shared_preference_app_group/shared_preference_app_group.dart';
// import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await SharedPreferenceAppGroup.setAppGroup("group.id.bee.appshare");

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: SplashPage());
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _onInit();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _onInit() async {
    await Future.delayed(const Duration(seconds: 2));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  List<String>? sharedFile;
  File? imageFile;
  List<FileInfo> files=[];

  @override
  void initState() {
    super.initState();
    _onInit();
  }

  void _onInit() async {
    // sharedFile = await SharedPreferenceAppGroup.getString("shared_file");
    // print("sharedFile: $sharedFile");
    // setState(() {});
    // await SharedPreferenceAppGroup.removeAll();
    // final pref = await SharedPreferences.getInstance();
    // sharedFile = pref.getString("shared_file");
    // await SharedPreferenceAppGroup.removeAll();
    // pref.remove("shared_file");

    sharedFile = await AppGroup.getList("shared_files");
    // imageFile = File(sharedFile!);
    // print("sharedFile: $sharedFile");
    if (sharedFile != null) {
      for (var i = 0; i < sharedFile!.length; i++) {
        final info = await getFileInfo(sharedFile![i]);
        print("=== $i ===");
        print("PATH = ${info.path}");
        print("URI = ${info.uri}");
        print("NAME = ${info.name}");
        print("TYPE = ${info.type}");
        print("SIZE = ${info.sizeBytes}");
        print("SIZE LABEL = ${info.sizeLabel}");
        print("THUMBNAIL = ${info.thumbnailBytes}");
        print("DURATION = ${info.duration}");
        files.add(info);
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: files.isEmpty
            ? Center(child: Text("App opened normally"))
            : ListView(
                children: files
                    .map(
                      (f) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 80,
                            width: 80,
                            child: Image.memory(f.thumbnailBytes!),
                          ),
                          Text(f.name),
                        ],
                      ),
                    )
                    .toList(),
              ),
      ),
    );
  }
}
