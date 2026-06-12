import 'package:flutter/material.dart';

// Global notifier — synced with Firestore on login
ValueNotifier<int> globalPulseRewards = ValueNotifier<int>(0);