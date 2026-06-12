import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class ManualLocationSearch extends StatefulWidget {
  const ManualLocationSearch({super.key});

  @override
  State<ManualLocationSearch> createState() => _ManualLocationSearchState();
}

class _ManualLocationSearchState extends State<ManualLocationSearch> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _placeList = [];

  // Using the API key you provided earlier
  final String placesApiKey = 'AIzaSyBaf0_tmICjkl8-u7c4akzphbv8OJ47mhM';

  // Fetches autocomplete suggestions as the user types
  void _getSuggestions(String input) async {
    if (input.isEmpty) {
      setState(() => _placeList = []);
      return;
    }

    // Limits search results to India (components=country:in)
    String request = 'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$placesApiKey&components=country:in';

    try {
      var response = await http.get(Uri.parse(request));
      if (response.statusCode == 200) {
        setState(() {
          _placeList = json.decode(response.body)['predictions'];
        });
      }
    } catch (e) {
      print("Error fetching places: $e");
    }
  }

  // Gets the exact Lat/Lng coordinates when a user taps a suggestion
  void _getPlaceDetails(String placeId) async {
    String request = 'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$placesApiKey';

    try {
      var response = await http.get(Uri.parse(request));
      if (response.statusCode == 200) {
        var result = json.decode(response.body)['result'];
        var location = result['geometry']['location'];

        // Package the new coordinates into a Position object
        Position selectedPosition = Position(
          longitude: location['lng'],
          latitude: location['lat'],
          timestamp: DateTime.now(),
          accuracy: 100,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );

        // Send this new location back to the Dashboard
        Navigator.pop(context, selectedPosition);
      }
    } catch (e) {
      print("Error fetching details: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Location')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _getSuggestions,
              decoration: InputDecoration(
                  hintText: 'Search for a street, area, or city...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _placeList = []);
                    },
                  )
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _placeList.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.location_on, color: Colors.red),
                  title: Text(_placeList[index]['description']),
                  onTap: () {
                    _getPlaceDetails(_placeList[index]['place_id']);
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}