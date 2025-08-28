import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  String? localPdfPath;
  String progress = "Starting...";

  @override
  void initState() {
    super.initState();
    downloadPdf();
  }

  Future<void> downloadPdf() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/sample.pdf';
      final file = File(filePath);

      if (await file.exists()) {
        setState(() => localPdfPath = filePath);
        return;
      }

      final url = Uri.parse(
        'https://drive.usercontent.google.com/download?id=11NgYJzE1YBqTjIW8q6ILv2rFid-2raOB&export=download&authuser=0',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
        setState(() => localPdfPath = filePath);
      } else {
        setState(
          () => progress =
              "Failed to download PDF (code: ${response.statusCode})",
        );
      }
    } catch (e) {
      setState(() => progress = "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (localPdfPath == null) {
      return Scaffold(body: Center(child: Text(progress)));
    }

    return Scaffold(body: SfPdfViewer.file(File(localPdfPath!)));
  }
}
