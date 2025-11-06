import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  Future<Map<String, dynamic>>? _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = _loadWeather();
  }

  Future<Map<String, dynamic>> _loadWeather() async {
    final hasPermission = await _ensureLocationPermission();
    if (!hasPermission) {
      return {'error': 'Location permission denied'};
    }
    final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best);
    // Using open-meteo (no API key) for demo
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=${position.latitude}&longitude=${position.longitude}&current=temperature_2m,weathercode,wind_speed_10m',
    );
    final res = await http.get(uri);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body) as Map<String, dynamic>;
    }
    return {'error': 'Failed to fetch weather (${res.statusCode})'};
  }

  Future<bool> _ensureLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always || permission == LocationPermission.whileInUse;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData) {
          return const Center(child: Text('No data'));
        }
        final data = snapshot.data!;
        if (data.containsKey('error')) {
          return Center(child: Text(data['error'] as String));
        }
        final current = (data['current'] as Map<String, dynamic>?);
        final temp = current?['temperature_2m'];
        final wind = current?['wind_speed_10m'];
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Current Weather', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.thermostat),
                  const SizedBox(width: 8),
                  Text(temp != null ? '$temp °C' : 'N/A'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.air),
                  const SizedBox(width: 8),
                  Text(wind != null ? '$wind m/s wind' : 'N/A'),
                ],
              ),
              const Spacer(),
              Align(
                alignment: Alignment.bottomRight,
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => _weatherFuture = _loadWeather()),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}


