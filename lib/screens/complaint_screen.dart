import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

// This is the Complaint Screen
// Passengers use this to report issues with a bus
// They can describe the problem and submit it to the admin

class ComplaintScreen extends StatefulWidget {
  final int busID; // The bus being complained about
  final String busNumber; // Bus number shown on screen

  const ComplaintScreen(
      {super.key, required this.busID, required this.busNumber});

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  bool _isLoading = false;
  String _message = '';
  bool _isSuccess = false;

  // Submits the complaint to the backend
  Future<void> _submitComplaint() async {
    if (_descriptionController.text.trim().isEmpty) {
      setState(() {
        _message = 'Please describe the issue';
        _isSuccess = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    // Get passenger ID from phone storage
    final prefs = await SharedPreferences.getInstance();
    final passengerID = prefs.getInt('userID') ?? 0;

    final result = await ApiService.submitComplaint(
      passengerID,
      widget.busID,
      _descriptionController.text.trim(),
    );

    setState(() {
      _isLoading = false;
      _message = result['message'];
      _isSuccess = result['success'];
    });

    // Clear the form if successful
    if (result['success']) {
      _descriptionController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a3a5c),
        title: const Text('Submit Complaint',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bus info card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          const Icon(Icons.directions_bus, color: Colors.red),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Reporting issue for',
                            style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(
                          'Bus ${widget.busNumber}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Complaint form
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Describe the issue',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 6),
                    const Text(
                        'Please provide as much detail as possible about the incident',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 12),

                    // Description text box
                    TextField(
                      controller: _descriptionController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText:
                            'e.g. Driver was speeding and being reckless...',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Message (success or error)
                    if (_message.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _isSuccess
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color:
                                  _isSuccess ? Colors.green : Colors.red),
                        ),
                        child: Row(
                          children: [
                            Icon(
                                _isSuccess
                                    ? Icons.check_circle
                                    : Icons.error,
                                color:
                                    _isSuccess ? Colors.green : Colors.red),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(_message,
                                    style: TextStyle(
                                        color: _isSuccess
                                            ? Colors.green
                                            : Colors.red))),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _submitComplaint,
                        icon: const Icon(Icons.send),
                        label: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Submit Complaint',
                                style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}