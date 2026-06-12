import 'package:flutter/material.dart';

import '../cab/cab_booking_screen.dart';

class CabTab extends StatelessWidget {
  const CabTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const CabBookingScreen(showAsTab: true);
  }
}

