import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ConsistencyScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final Widget? floatingActionButton;
  final List<Widget>? actions;
  final Widget? drawer;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;

  const ConsistencyScaffold({
    super.key,
    required this.body,
    this.title,
    this.floatingActionButton,
    this.actions,
    this.drawer,
    this.backgroundColor,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: title != null
          ? AppBar(
              title: Text(
                title!,
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
              ),
              actions: actions,
              elevation: 0,
              backgroundColor: Colors.transparent,
            )
          : null,
      drawer: drawer,
      body: Stack(
        children: [
          body,
        ],
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
