import 'package:flutter/material.dart';
import 'package:travel/screen/trip_add.dart';
import 'package:travel/screen/trip_db_helper.dart';
import 'package:travel/screen/trip_models.dart';
import 'dart:io';

class TripPlane extends StatefulWidget {
  const TripPlane({Key? key}) : super(key: key);

  @override
  _TripPlaneState createState() => _TripPlaneState();
}

class _TripPlaneState extends State<TripPlane> {
  List<TripPlan> _tripPlans = [];
  bool _isLoading = true;
  final TripPlanDBHelper _dbHelper = TripPlanDBHelper();

  @override
  void initState() {
    super.initState();
    _loadTripPlans();
  }

  Future<void> _loadTripPlans() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final plans = await _dbHelper.getAllTripPlans();
      if (!mounted) return;

      setState(() {
        _tripPlans = plans;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading plans: $e')));
    }
  }

  Future<void> _deleteTripPlan(int id, int index, String title) async {
    try {
      await _dbHelper.deleteTripPlan(id);
      setState(() {
        _tripPlans.removeAt(index);
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$title has been deleted')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error deleting trip: $e')));
      }
    }
  }

  Future<void> _navigateToAddPlan() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddPlan()),
    );

    if (result == true) {
      await _loadTripPlans(); // Force reload data from database
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Places To Travel",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
          onPressed: () => Navigator.pop(context, true),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.black),
            onPressed:
                _navigateToAddPlan, // Fixed: Just call the method directly
          ),
        ],
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEEEEEE), height: 1),
        ),
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _tripPlans.isEmpty
              ? const Center(child: Text('No trip plans available.'))
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _tripPlans.length,
                itemBuilder: (context, index) {
                  final tripPlan = _tripPlans[index];
                  return Dismissible(
                    key: Key(tripPlan.id.toString()),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (direction) async {
                      return await showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: const Text("Confirm"),
                            content: const Text(
                              "Are you sure you want to delete this trip plan?",
                            ),
                            actions: [
                              TextButton(
                                onPressed:
                                    () => Navigator.of(context).pop(false),
                                child: const Text("CANCEL"),
                              ),
                              TextButton(
                                onPressed:
                                    () => Navigator.of(context).pop(true),
                                child: const Text("DELETE"),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    onDismissed: (direction) async {
                      await _deleteTripPlan(
                        tripPlan.id!,
                        index,
                        tripPlan.title,
                      );
                    },
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20.0),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.delete, color: Colors.grey),
                      ),
                    ),
                    child: GestureDetector(
                      onLongPress: () async {
                        final result = await showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text("Options"),
                              content: const Text(
                                "What would you like to do with this trip plan?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed:
                                      () => Navigator.of(context).pop("cancel"),
                                  child: const Text("CANCEL"),
                                ),
                                TextButton(
                                  onPressed:
                                      () => Navigator.of(context).pop("delete"),
                                  child: const Text("DELETE"),
                                ),
                              ],
                            );
                          },
                        );

                        if (result == "delete") {
                          await _deleteTripPlan(
                            tripPlan.id!,
                            index,
                            tripPlan.title,
                          );
                        }
                      },
                      child: TravelPlaceCard(
                        image: tripPlan.image,
                        place: tripPlan.title,
                        location: tripPlan.location,
                        status: 'Pending',
                      ),
                    ),
                  );
                },
              ),
    );
  }
}

class TravelPlaceCard extends StatelessWidget {
  final String image;
  final String place;
  final String location;
  final String status;

  const TravelPlaceCard({
    Key? key,
    required this.image,
    required this.place,
    required this.location,
    required this.status,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child:
                  image.startsWith('assets')
                      ? Image.asset(
                        image,
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                      )
                      : Image.file(
                        File(image),
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 96,
                            height: 96,
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.broken_image,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    place,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        location,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
