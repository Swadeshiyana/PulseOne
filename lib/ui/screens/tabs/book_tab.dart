import 'package:flutter/material.dart';

import '../book/ambulance_booking_screen.dart';

class BookTab extends StatelessWidget {
  const BookTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const AmbulanceBookingScreen(showAsTab: true);
  }
}

