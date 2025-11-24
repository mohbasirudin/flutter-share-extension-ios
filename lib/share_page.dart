import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class ShareExtensionPage extends StatefulWidget {
  const ShareExtensionPage({super.key});

  @override
  State<ShareExtensionPage> createState() => _ShareExtensionPageState();
}

class _ShareExtensionPageState extends State<ShareExtensionPage> {
  static const channel = MethodChannel('share_extension_channel');

  String? sharedText;
  String? sharedURL;

  @override
  void initState() {
    super.initState();

    channel.setMethodCallHandler((call) async {
      print("Method call: ${call.method}");
      if (call.method == "onData") {
        setState(() {
          sharedText = call.arguments["text"];
          sharedURL = call.arguments["url"];
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text("Shared: \nText: $sharedText\nURL: $sharedURL"),
      ),
    );
  }
}
