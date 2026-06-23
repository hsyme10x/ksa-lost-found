import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

void launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      debugPrint('Could not launch $url');
    }
  }