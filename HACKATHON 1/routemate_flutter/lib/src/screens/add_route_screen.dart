import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:routemate_flutter/src/providers/auth_provider.dart';
import 'package:routemate_flutter/src/providers/route_provider.dart';

class AddRouteScreen extends StatefulWidget {
  const AddRouteScreen({super.key});

  @override
  State<AddRouteScreen> createState() => _AddRouteScreenState();
}

class _AddRouteScreenState extends State<AddRouteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _startAddressController = TextEditingController();
  final _endAddressController = TextEditingController();
  int _departureHour = 8, _departureMinute = 0;
  int _returnHour = 18, _returnMinute = 0;
  List<bool> _selectedDays = [true, true, true, true, true, false, false];
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _startAddressController.dispose();
    _endAddressController.dispose();
    super.dispose();
  }

  Future<void> _addRoute() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?['id'] ?? 0;

    // Default coordinates (Gwalior, India) - in production use geocoding
    final daysOfWeek = <int>[];
    for (int i = 0; i < 7; i++) {
      if (_selectedDays[i]) daysOfWeek.add(i + 1);
    }

    final success = await context.read<RouteProvider>().addRoute(
          userId,
          _nameController.text.trim(),
          26.2183, // Gwalior default lat
          78.1828, // Gwalior default lng
          26.2183,
          78.1828,
          _startAddressController.text.trim(),
          _endAddressController.text.trim(),
          _departureHour,
          _departureMinute,
          _returnHour,
          _returnMinute,
          daysOfWeek,
        );

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Route added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to add route'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Route'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Route Name',
                  hintText: 'e.g., Office Commute, College Route',
                  prefixIcon: Icon(Icons.label_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter a route name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _startAddressController,
                decoration: const InputDecoration(
                  labelText: 'Start Location',
                  hintText: 'e.g., Ashok Nagar, Gwalior',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter start location' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _endAddressController,
                decoration: const InputDecoration(
                  labelText: 'End Location',
                  hintText: 'e.g., TIT College, Gwalior',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter end location' : null,
              ),
              const SizedBox(height: 16),
              const Text(
                'Days of Week',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  final isFull = i < 5;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDays[i] = !_selectedDays[i]),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _selectedDays[i]
                            ? const Color(0xFF2E7D32)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            color: _selectedDays[i] ? Colors.white : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Departure Time', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: _departureHour,
                                items: List.generate(24, (h) => DropdownMenuItem(
                                  value: h,
                                  child: Text('${h.toString().padLeft(2, '0')}:00'),
                                )),
                                onChanged: (v) => setState(() => _departureHour = v!),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.arrow_right_alt_rounded),
                            ),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                value: _departureMinute,
                                items: const [0, 15, 30, 45].map((m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(':MM'),
                                )).toList(),
                                onChanged: (v) => setState(() => _departureMinute = v!),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Return Time', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                value: _returnHour,
                                items: List.generate(24, (h) => DropdownMenuItem(
                                  value: h,
                                  child: Text('${h.toString().padLeft(2, '0')}:00'),
                                )),
                                onChanged: (v) => setState(() => _returnHour = v!),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.arrow_right_alt_rounded),
                            ),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                value: _returnMinute,
                                items: const [0, 15, 30, 45].map((m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(':MM'),
                                )).toList(),
                                onChanged: (v) => setState(() => _returnMinute = v!),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _addRoute,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Add Route', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
