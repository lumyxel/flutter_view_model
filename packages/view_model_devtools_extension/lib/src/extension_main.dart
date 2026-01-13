import 'package:flutter/material.dart';

import 'graph/graph_view.dart';

class ExtensionMain extends StatefulWidget {
  const ExtensionMain({super.key});

  @override
  State<ExtensionMain> createState() => _ExtensionMainState();
}

class _ExtensionMainState extends State<ExtensionMain> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: GraphView(),
    );
  }
}
