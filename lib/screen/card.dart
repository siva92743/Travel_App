import 'dart:io';
import 'package:flutter/material.dart';
import 'package:travel/screen/edit_memory.dart';
import 'package:travel/screen/memory.dart';
import 'package:travel/screen/memory_db_helper.dart';
import 'package:travel/screen/full_screen_gallery.dart';

class CardMemory extends StatefulWidget {
  final Map<String, dynamic> destination;

  const CardMemory({super.key, required this.destination});

  @override
  _CardMemoryState createState() => _CardMemoryState();
}

class _CardMemoryState extends State<CardMemory> {
  final MemoryDBHelper _dbHelper = MemoryDBHelper();
  late Memory _memory;
  bool _isLoading = true;
  bool _isFavorite = false;
  bool _isDeleting = false;

  List<String> _galleryImages = [];
  int _selectedImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadMemoryDetails();
  }

  Future<void> _loadMemoryDetails() async {
    try {
      final int? id = widget.destination['id'];

      if (id != null) {
        final memory = await _dbHelper.getMemory(id);

        if (memory != null && mounted) {
          _updateMemoryState(memory);
        } else {
          _createMemoryFromMap();
        }
      } else {
        _createMemoryFromMap();
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error loading memory details: ${e.toString()}');
        _createMemoryFromMap();
      }
    }
  }

  void _updateMemoryState(Memory memory) {
    setState(() {
      _memory = memory;
      _isLoading = false;
      _isFavorite = memory.isFavorite ?? false;
      _loadGalleryImagesFromMemory();
    });
  }

  void _loadGalleryImagesFromMemory() {
    _galleryImages = [_memory.image];
    if (_memory.additionalImages != null &&
        _memory.additionalImages!.isNotEmpty) {
      _galleryImages.addAll(_memory.additionalImages!);
    }
    if (_galleryImages.isEmpty) {
      _galleryImages = [''];
    }
    _selectedImageIndex = 0;
  }

  void _createMemoryFromMap() {
    final Map<String, dynamic> dest = widget.destination;
    setState(() {
      _memory = Memory(
        id: dest['id'],
        title: dest['title'] ?? 'Unknown Title',
        location: dest['location'] ?? 'Unknown Location',
        description: dest['description'] ?? '',
        image: dest['image'] ?? '',
        isFavorite: dest['isFavorite'] ?? false,
        additionalImages: dest['additionalImages'] ?? [],
      );
      _isLoading = false;
      _isFavorite = _memory.isFavorite ?? false;
      _loadGalleryImagesFromMemory();
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _toggleFavorite() async {
    setState(() {
      _isFavorite = !_isFavorite;
      _memory.isFavorite = _isFavorite;
    });

    try {
      if (_memory.id != null) {
        await _dbHelper.updateMemory(_memory);
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error updating favorite status: ${e.toString()}');
      }
    }
  }

  Future<void> _editMemory() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditMemory(memory: _memory)),
    );

    // Handle the result returned from the EditMemory screen
    if (result != null && mounted) {
      if (result['deleted'] == true) {
        // If memory was deleted, return to previous screen with deletion info
        Navigator.pop(context, {'deleted': true, 'id': _memory.id});
      } else if (result['updated'] == true) {
        // If memory was updated, update the memory state directly from result data
        final updatedMemory = Memory(
          id: result['id'],
          title: result['title'],
          location: result['location'],
          description: result['description'],
          image: result['image'],
          additionalImages: result['additionalImages'],
          isFavorite: result['isFavorite'],
        );
        _updateMemoryState(updatedMemory);
      }
    }
  }

  Future<void> _showDeleteConfirmation() {
    return showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Memory?'),
            content: const Text(
              'This action cannot be undone. Are you sure you want to delete this memory?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: _deleteMemory,
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }

  Future<void> _deleteMemory() async {
    Navigator.pop(context); // Close dialog

    if (!mounted) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      if (_memory.id != null) {
        await _dbHelper.deleteMemory(_memory.id!);
        if (mounted) {
          Navigator.pop(context, {'deleted': true, 'id': _memory.id});
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error deleting memory: ${e.toString()}');
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  Widget _buildImageWidget(String imagePath) {
    if (imagePath.isEmpty) {
      return Container(color: Colors.grey);
    }
    try {
      return Image.file(File(imagePath), fit: BoxFit.cover);
    } catch (e) {
      return Container(
        color: Colors.grey.shade300,
        child: Icon(Icons.image_not_supported, color: Colors.grey.shade700),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          if (_isLoading || _isDeleting)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFF04514A)),
            )
          else
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  backgroundColor: const Color(0xFF04514A),
                  leading: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.black,
                        size: 16,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.white),
                      onPressed: _showDeleteConfirmation,
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (_galleryImages.isNotEmpty &&
                                _galleryImages.first.isNotEmpty) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => FullScreenGallery(
                                        images: _galleryImages,
                                        initialIndex: _selectedImageIndex,
                                      ),
                                ),
                              );
                            }
                          },
                          child:
                              _galleryImages.isNotEmpty
                                  ? _buildImageWidget(
                                    _galleryImages[_selectedImageIndex],
                                  )
                                  : Container(color: Colors.grey),
                        ),
                        Positioned(
                          right: 16,
                          bottom: 16,
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: Icon(
                                _isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: _isFavorite ? Colors.red : Colors.grey,
                              ),
                              onPressed: _toggleFavorite,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_galleryImages.length > 1)
                          SizedBox(
                            height: 80,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _galleryImages.length,
                              itemBuilder: (context, index) {
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedImageIndex = index;
                                    });
                                  },
                                  child: Container(
                                    width: 80,
                                    height: 80,
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color:
                                            _selectedImageIndex == index
                                                ? Colors.blue
                                                : Colors.grey.shade300,
                                        width: 2,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: _buildImageWidget(
                                      _galleryImages[index],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        const SizedBox(height: 24),
                        Text(
                          _memory.title,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.grey.shade400,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _memory.location,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          "Description",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _memory.description,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ],
            ),

          // Bottom center edit button
          if (!_isLoading && !_isDeleting)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: IconButton(
                  onPressed: _editMemory,
                  icon: const Icon(Icons.edit),
                  color: Colors.black,
                  iconSize: 30, // You can adjust the size
                ),
              ),
            ),
        ],
      ),
    );
  }
}
