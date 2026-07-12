import 'dart:convert';
import 'package:http/http.dart' as http;

// This is your laptop's IP address - the app uses this to find your PHP backend
// Think of it as the address of your local server
const String baseUrl = 'http://192.168.8.103/citybus';

class ApiService {
  
  // LOGIN
  // Sends email and password to login.php and gets back user details
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // GET ALL BUSES
  // Fetches all active buses with their locations from get_buses.php
  static Future<Map<String, dynamic>> getBuses() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_buses.php'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // UPDATE LOCATION
  // Sends driver's GPS location to update_location.php
  static Future<Map<String, dynamic>> updateLocation(
      int busID, double latitude, double longitude, double speed) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_location.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'busID': busID,
          'latitude': latitude,
          'longitude': longitude,
          'speed': speed,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // SUBMIT COMPLAINT
  // Sends passenger complaint to submit_complaint.php
  static Future<Map<String, dynamic>> submitComplaint(
      int passengerID, int busID, String description) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/submit_complaint.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'passengerID': passengerID,
          'busID': busID,
          'description': description,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // SUBMIT RATING
  // Sends passenger rating to submit_rating.php
  static Future<Map<String, dynamic>> submitRating(
      int passengerID, int busID, int score, String feedback) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/submit_rating.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'passengerID': passengerID,
          'busID': busID,
          'score': score,
          'feedback': feedback,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // GET VIOLATIONS
  // Fetches all violations from get_violations.php
  static Future<Map<String, dynamic>> getViolations() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_violations.php'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // REGISTER
  // Creates a new passenger account
  static Future<Map<String, dynamic>> register(
      String name, String email, String password, String phone) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }
  
  // TOGGLE TRIP
  // Starts or stops a bus trip
  static Future<Map<String, dynamic>> toggleTrip(int busID, int isActive) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/toggle_trip.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'busID': busID,
          'is_active': isActive,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // GET DRIVER BUS
  // Gets the bus assigned to a specific driver
  static Future<Map<String, dynamic>> getDriverBus(int driverID) async {
    try {
      final response = await http.get(
          Uri.parse('$baseUrl/get_driver_bus.php?driverID=$driverID'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // GET USERS
  static Future<Map<String, dynamic>> getUsers(String role) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_users.php?role=$role'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // ADD USER
  static Future<Map<String, dynamic>> addUser(String name, String email, String password, String role, String phone) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_user.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password, 'role': role, 'phone': phone}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // ADD BUS
  static Future<Map<String, dynamic>> addBus(String busNumber, String plateNumber, int capacity, int routeID, int ownerID, int driverID) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_bus.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'busNumber': busNumber, 'plateNumber': plateNumber, 'capacity': capacity, 'routeID': routeID, 'ownerID': ownerID, 'driverID': driverID}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // GET COMPLAINTS
  static Future<Map<String, dynamic>> getComplaints() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_complaints.php'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // RESOLVE COMPLAINT
  static Future<Map<String, dynamic>> resolveComplaint(int complaintID) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/resolve_complaint.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'complaintID': complaintID}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // GET ROUTES
  static Future<Map<String, dynamic>> getRoutes() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_routes.php'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }
}