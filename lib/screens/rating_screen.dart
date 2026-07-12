import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

// This is the Rating Screen
// Passengers use this to rate a bus service from 1 to 5 stars
// They can also leave written feedback

class RatingScreen extends StatefulWidget {
  final int busID;
  final String busNumber;

  const RatingScreen(
      {super.key, required this.busID, required this.busNumber});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _selectedStars = 0; // How many stars the passenger selected
  final TextEditingController _feedbackController = TextEditingController();
  bool _isLoading = false;
  String _message = '';
  bool _isSuccess = false;

  // Submits the rating to the backend
  Future<void> _submitRating() async {
    if (_selectedStars == 0) {
      setState(() {
        _message = 'Please select a star rating';
        _isSuccess = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final passengerID = prefs.getInt('userID') ?? 0;

    final result = await ApiService.submitRating(
      passengerID,
      widget.busID,
      _selectedStars,
      _feedbackController.text.trim(),
    );

    setState(() {
      _isLoading = false;
      _message = result['message'];
      _isSuccess = result['success'];
    });

    if (result['success']) {
      _feedbackController.clear();
      setState(() => _selectedStars = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a3a5c),
        title: const Text('Rate this Bus',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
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
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.star, color: Colors.amber),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Rating for',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 12)),
                        Text('Bus ${widget.busNumber}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Rating card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('How was your experience?',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),

                    // Star rating row
                    // Tapping a star selects that rating
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedStars = index + 1),
                          child: Icon(
                            index < _selectedStars
                                ? Icons.star
                                : Icons.star_border,
                            color: Colors.amber,
                            size: 48,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 10),

                    // Rating label
                    Text(
                      _selectedStars == 0
                          ? 'Tap a star to rate'
                          : _selectedStars == 1
                              ? '😞 Very Poor'
                              : _selectedStars == 2
                                  ? '😐 Poor'
                                  : _selectedStars == 3
                                      ? '🙂 Average'
                                      : _selectedStars == 4
                                          ? '😊 Good'
                                          : '😁 Excellent!',
                      style: TextStyle(
                        fontSize: 16,
                        color: _selectedStars == 0
                            ? Colors.grey
                            : Colors.amber.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Feedback text box
                    TextField(
                      controller: _feedbackController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Leave a comment (optional)...',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Message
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
                        onPressed: _isLoading ? null : _submitRating,
                        icon: const Icon(Icons.star),
                        label: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Submit Rating',
                                style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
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