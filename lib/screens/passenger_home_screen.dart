import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import 'complaint_screen.dart';
import 'rating_screen.dart';
import 'login_screen.dart';

class PassengerHomeScreen extends StatefulWidget {
  const PassengerHomeScreen({super.key});

  @override
  State<PassengerHomeScreen> createState() => _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends State<PassengerHomeScreen> {
  List<dynamic> _buses = [];
  bool _isLoading = true;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadBuses();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _userName = prefs.getString('name') ?? 'Passenger');
  }

  Future<void> _loadBuses() async {
    setState(() => _isLoading = true);
    final result = await ApiService.getBuses();
    setState(() {
      _isLoading = false;
      if (result['success']) {
        _buses = result['buses'];
      }
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  // Returns color based on bus speed
  Color _getSpeedColor(dynamic speed) {
    if (speed == null) return Colors.grey;
    if (speed > 60) return Colors.red;
    if (speed > 40) return Colors.orange;
    return Colors.green;
  }

  // Opens Google Maps with the bus location
  void _launchMap(String url) async {
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url),
            mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Could not launch map: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a3a5c),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CityBus',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            Text('Welcome, $_userName',
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadBuses,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadBuses,
              child: Column(
                children: [
                  // Header info bar
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: const Color(0xFF1D9E75),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_bus,
                            color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '${_buses.length} Active Buses',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        const Icon(Icons.circle,
                            color: Colors.greenAccent, size: 10),
                        const SizedBox(width: 4),
                        const Text('Live',
                            style: TextStyle(
                                color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),

                  // Bus list
                  Expanded(
                    child: _buses.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.directions_bus,
                                    size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text('No active buses at the moment',
                                    style: TextStyle(color: Colors.grey)),
                                SizedBox(height: 8),
                                Text('Pull down to refresh',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _buses.length,
                            itemBuilder: (context, index) {
                              final bus = _buses[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Route info row
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1D9E75),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'Route ${bus['routeNumber'] ?? 'N/A'}',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              '${bus['startLocation']} → ${bus['endLocation']}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                          // Live badge
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: const Row(
                                              children: [
                                                Icon(Icons.circle,
                                                    size: 8,
                                                    color: Colors.green),
                                                SizedBox(width: 3),
                                                Text('Live',
                                                    style: TextStyle(
                                                        color: Colors.green,
                                                        fontSize: 11)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      // Bus number and driver
                                      Row(
                                        children: [
                                          const Icon(Icons.directions_bus,
                                              size: 16, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(bus['busNumber'] ?? 'N/A',
                                              style: const TextStyle(
                                                  color: Colors.grey)),
                                          const SizedBox(width: 16),
                                          const Icon(Icons.person,
                                              size: 16, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(bus['driverName'] ?? 'N/A',
                                              style: const TextStyle(
                                                  color: Colors.grey)),
                                        ],
                                      ),
                                      const SizedBox(height: 8),

                                      // Speed indicator
                                      Row(
                                        children: [
                                          const Icon(Icons.speed,
                                              size: 16, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(
                                            bus['speed'] != null
                                                ? '${bus['speed']} km/h'
                                                : 'Speed: N/A',
                                            style: TextStyle(
                                              color: _getSpeedColor(
                                                  bus['speed']),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),

                                      // GPS Location row
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on,
                                              size: 16, color: Colors.red),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              bus['latitude'] != null
                                                  ? 'Lat: ${bus['latitude']}, Lng: ${bus['longitude']}'
                                                  : 'Location: Not available',
                                              style: const TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 12),
                                            ),
                                          ),
                                          if (bus['latitude'] != null)
                                            GestureDetector(
                                              onTap: () {
                                                final lat = bus['latitude'];
                                                final lng = bus['longitude'];
                                                final url =
                                                    'https://www.google.com/maps?q=$lat,$lng';
                                                _launchMap(url);
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade50,
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: const Row(
                                                  children: [
                                                    Icon(Icons.map,
                                                        size: 12,
                                                        color: Colors.blue),
                                                    SizedBox(width: 4),
                                                    Text('View on Map',
                                                        style: TextStyle(
                                                            color: Colors.blue,
                                                            fontSize: 11)),
                                                  ],
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      // Action buttons
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => RatingScreen(
                                                    busID: bus['busID'],
                                                    busNumber:
                                                        bus['busNumber'],
                                                  ),
                                                ),
                                              );
                                            },
                                            icon: const Icon(Icons.star,
                                                size: 16,
                                                color: Color(0xFF1D9E75)),
                                            label: const Text('Rate',
                                                style: TextStyle(
                                                    color:
                                                        Color(0xFF1D9E75))),
                                          ),
                                          TextButton.icon(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      ComplaintScreen(
                                                    busID: bus['busID'],
                                                    busNumber:
                                                        bus['busNumber'],
                                                  ),
                                                ),
                                              );
                                            },
                                            icon: const Icon(
                                                Icons.report_problem,
                                                size: 16,
                                                color: Colors.red),
                                            label: const Text('Complain',
                                                style: TextStyle(
                                                    color: Colors.red)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}