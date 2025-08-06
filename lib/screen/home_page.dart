// home_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel/screen/about.dart';
import 'package:travel/screen/add_memory.dart';
import 'package:travel/screen/card.dart';
import 'package:travel/screen/expense_list.dart';
import 'package:travel/screen/trip_plane.dart';
import 'package:travel/screen/memory.dart';
import 'package:travel/screen/memory_db_helper.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  String _selectedCategory = 'All';
  bool _isLoading = true;
  String _searchQuery = '';

  final List<String> categories = ['All'];
  final MemoryDBHelper _dbHelper = MemoryDBHelper();

  List<Map<String, dynamic>> destinations = [];

  List<Map<String, dynamic>> get filteredDestinations {
    // First filter by category
    List<Map<String, dynamic>> categoryFiltered;
    if (_selectedCategory == 'All') {
      categoryFiltered = destinations;
    } else if (_selectedCategory == 'Favourite') {
      categoryFiltered = destinations.where((d) => d['isFavorite'] == true).toList();
    } else {
      categoryFiltered = destinations.where((d) => d['title'] == _selectedCategory).toList();
    }
    
    // Then apply search filter if search query exists
    if (_searchQuery.isEmpty) {
      return categoryFiltered;
    } else {
      return categoryFiltered.where((d) => 
        (d['title']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
        (d['location']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
        (d['description']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
      ).toList();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  // Load memories from database
  Future<void> _loadMemories() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Get memories from database
      final List<Memory> memories = await _dbHelper.getAllMemories();

      // Convert Memory objects to Map format for the UI
      final List<Map<String, dynamic>> loadedDestinations =
          memories
              .map(
                (memory) => {
                  'id': memory.id,
                  'title': memory.title,
                  'location': memory.location,
                  'description': memory.description,
                  'image': memory.image,
                  'isFavorite': memory.isFavorite ?? false,
                },
              )
              .toList();

      // Extract unique categories from memories
      final Set<String> uniqueCategories = {'All'};
      // for (var memory in memories) {
      //   uniqueCategories.add(memory.location);
      // }

      setState(() {
        destinations = loadedDestinations;
        categories.clear();
        categories.addAll(uniqueCategories);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      // Show error if database loading fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading memories: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Navigate to add memory screen
  Future<void> _navigateAndAddMemory(BuildContext context) async {
    final newMemory = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddMemory()),
    );

    if (newMemory != null) {
      // Reload all memories to ensure consistency
      _loadMemories();
      // no need this titile btn
      // Add new category if it doesn't exist
      // if (!categories.contains(newMemory['title'])) {
      //   setState(() {
      //     categories.add(newMemory['title']);
      //   });
      // }
    }
  }

  // Navigate to memory details screen
  Future<void> _viewMemoryDetails(Map<String, dynamic> destination) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CardMemory(destination: destination)),
    );

    // Check if memory was updated or deleted
    if (result != null) {
      if (result['deleted'] == true) {
        // Memory was deleted, reload memories
        _loadMemories();
      } else {
        // Memory was updated, reload memories
        _loadMemories();
      }
    }
  }

  // Toggle favorite status
  Future<void> _toggleFavorite(Map<String, dynamic> destination) async {
    try {
      final int? id = destination['id'];
      if (id != null) {
        // Get memory from database
        final memory = await _dbHelper.getMemory(id);

        if (memory != null) {
          // Toggle favorite status
          memory.isFavorite = !(memory.isFavorite ?? false);

          // Update memory in database
          await _dbHelper.updateMemory(memory);

          // Reload memories to update UI
          _loadMemories();
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating favorite status: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Add WillPopScope to handle back button press
    return WillPopScope(
      onWillPop: () async {
        // Exit the app when back button is pressed
        SystemNavigator.pop();
        return false;
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.person, color: Colors.black54),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => About()),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  'Explore the world!',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                // Search Bar with working functionality
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search here',
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: Colors.grey),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Categories',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                // Category Chips with Favorite filter
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length + 1, // +1 for Favorite button
                    itemBuilder: (context, index) {
                      // Special case for Favorite button
                      if (index == categories.length) {
                        final isFavoriteSelected =
                            _selectedCategory == 'Favourite';
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategory = 'Favourite';
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color:
                                  isFavoriteSelected
                                      ? const Color(0xFF04514A)
                                      : Colors.grey[200],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                'Favourite',
                                style: TextStyle(
                                  color:
                                      isFavoriteSelected
                                          ? Colors.white
                                          : Colors.black87,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      // Regular categories
                      final category = categories[index];
                      final isSelected = _selectedCategory == category;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? const Color(0xFF04514A)
                                    : Colors.grey[200],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Text(
                              category,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Memory Cards
                Expanded(
                  child:
                      _isLoading
                          ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF04514A),
                            ),
                          )
                          : filteredDestinations.isEmpty
                          ? const Center(child: Text('No memories found'))
                          : GridView.count(
                            crossAxisCount: 2,
                            childAspectRatio: 0.85,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            children: List.generate(filteredDestinations.length, (
                              index,
                            ) {
                              final destination = filteredDestinations[index];
                              return _buildDestinationCard(destination);
                            }),
                          ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Navigation Bar
        bottomNavigationBar: Container(
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 0, () {}),
              _buildNavItem(Icons.add, 1, () => _navigateAndAddMemory(context)),
              _buildNavItem(Icons.bookmark_border, 2, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => TripPlane()),
                );
              }),
              _buildNavItem(Icons.monetization_on_outlined, 3, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ExpenseListPage()),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        setState(() => _currentIndex = index);
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Icon(
          icon,
          size: 26,
        ),
      ),
    );
  }

  Widget _buildDestinationCard(Map<String, dynamic> destination) {
    String imageUrl = destination['image'] ?? '';
    String title = destination['title'] ?? 'Unknown Title';
    String location = destination['location'] ?? 'Unknown Location';

    ImageProvider imageProvider;

    if (imageUrl.startsWith('http')) {
      imageProvider = NetworkImage(imageUrl);
    } else if (imageUrl.startsWith('assets/')) {
      imageProvider = AssetImage(imageUrl);
    } else {
      imageProvider = FileImage(File(imageUrl));
    }

    return GestureDetector(
      onTap: () => _viewMemoryDetails(destination),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 2),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: imageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    location,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              
            ),
            
          ],
        ),
      ),
    );
  }
}