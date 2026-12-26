import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:routemate_flutter/src/providers/route_provider.dart';

class RideRequestsScreen extends StatefulWidget {
  const RideRequestsScreen({super.key});

  @override
  State<RideRequestsScreen> createState() => _RideRequestsScreenState();
}

class _RideRequestsScreenState extends State<RideRequestsScreen> {
  @override
  Widget build(BuildContext context) {
    final routeProvider = context.watch<RouteProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ride Requests'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: routeProvider.rideRequests.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox_rounded, size: 80, color: Colors.grey.shade300),
                    const SizedBox(height: 20),
                    const Text(
                      'No Ride Requests',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'When someone requests a ride, it will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: routeProvider.rideRequests.length,
                itemBuilder: (context, index) {
                  final request = routeProvider.rideRequests[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.directions_car_rounded),
                      title: Text('Ride Request #${request['id']}'),
                      subtitle: Text('Status: ${request['status']}'),
                      trailing: Chip(
                        label: Text(request['status']),
                        backgroundColor: request['status'] == 'pending'
                            ? Colors.orange.shade100
                            : request['status'] == 'accepted'
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
