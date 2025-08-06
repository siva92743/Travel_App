import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:travel/screen/memory.dart';
import 'package:travel/screen/memory_db_helper.dart';

class EditMemory extends StatefulWidget {
  final Memory memory;

  const EditMemory({super.key, required this.memory});

  @override
  _EditMemoryState createState() => _EditMemoryState();
}

class _EditMemoryState extends State<EditMemory> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  List<String> selectedImageUrls = [];
  bool _isLoading = false;
  bool _isDeleting = false;

  final MemoryDBHelper _dbHelper = MemoryDBHelper();

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadImages();
  }

  void _initializeControllers() {
    _titleController.text = widget.memory.title;
    _locationController.text = widget.memory.location;
    _descriptionController.text = widget.memory.description;
  }

  void _loadImages() {
    // Add main image first
    if (widget.memory.image.isNotEmpty) {
      selectedImageUrls.add(widget.memory.image);
    }
    
    // Add additional images if they exist
    if (widget.memory.additionalImages != null && widget.memory.additionalImages!.isNotEmpty) {
      selectedImageUrls.addAll(widget.memory.additionalImages!);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // Slightly compress for better performance
      );
      
      if (pickedFile != null && mounted) {
        setState(() {
          selectedImageUrls.add(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error picking image: ${e.toString()}');
      }
    }
  }

  void _removeImage(int index) {
    if (index < selectedImageUrls.length) {
      setState(() {
        selectedImageUrls.removeAt(index);
      });
    }
  }

  bool _isValidText(String text){
    final cleaned = text.trim();
    return cleaned.isNotEmpty && !RegExp(r'^[^a-zA-Z0-9]').hasMatch(cleaned);
  }

  bool _validateForm() {
    if (!_isValidText(_titleController.text)){
      _showErrorSnackBar('Please enter a valid title');
      return false;
    }
    
    if (!_isValidText(_locationController.text)){
      _showErrorSnackBar('Please enter a location');
      return false;
    }
    
    if (selectedImageUrls.isEmpty) {
      _showErrorSnackBar('Please select at least one image');
      return false;
    }
    
    return true;
  }

  Future<void> _updateMemory() async {
    // Validate form
    if (!_validateForm()) {
      return;
    }

    if (!mounted) return;

    try {
      setState(() {
        _isLoading = true;
      });

      // Update Memory object
      Memory updatedMemory = Memory(
        id: widget.memory.id,
        title: _titleController.text.trim(),
        location: _locationController.text.trim(),
        description: _descriptionController.text.trim(),
        image: selectedImageUrls.isNotEmpty ? selectedImageUrls.first : '',
        additionalImages: selectedImageUrls.length > 1 ? selectedImageUrls.sublist(1) : [],
        isFavorite: widget.memory.isFavorite,
      );

      // Update in database
      await _dbHelper.updateMemory(updatedMemory);

      // Create map for return data
      final Map<String, dynamic> returnData = {
        'id': updatedMemory.id,
        'title': updatedMemory.title,
        'location': updatedMemory.location,
        'description': updatedMemory.description,
        'image': updatedMemory.image,
        'additionalImages': updatedMemory.additionalImages,
        'isFavorite': updatedMemory.isFavorite,
        'updated': true,
      };

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      // Show success message
      _showSuccessSnackBar('Memory updated successfully!');

      // Return to previous screen with updated data
      Navigator.pop(context, returnData);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showErrorSnackBar('Error updating memory: ${e.toString()}');
    }
  }

  Future<void> _showDeleteConfirmation() {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Memory?'),
        content: const Text('This action cannot be undone. Are you sure you want to delete this memory?'),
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
      // Delete from database
      if (widget.memory.id != null) {
        await _dbHelper.deleteMemory(widget.memory.id!);
      }

      if (!mounted) return;

      // Show success message
      _showSuccessSnackBar('Memory deleted successfully!');

      // Return to previous screen with deletion info
      Navigator.pop(context, {'deleted': true, 'id': widget.memory.id});
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isDeleting = false;
      });

      _showErrorSnackBar('Error deleting memory: ${e.toString()}');
    }
  }

  Widget _buildImageThumbnail(String imagePath, int index) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: index == 0 ? const Color(0xFF04514A) : Colors.transparent,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: _buildImageWidget(imagePath),
        ),
        // Remove button
        Positioned(
          top: 4,
          right: 12,
          child: GestureDetector(
            onTap: () => _removeImage(index),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 16, color: Colors.black),
            ),
          ),
        ),
      ],
    );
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

  Widget _buildAddImageButton() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: 100,
        height: 100,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: Icon(Icons.add_photo_alternate, color: Colors.grey[500], size: 36),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Confirm exit without saving if changes were made
        final bool hasChanges = 
          _titleController.text != widget.memory.title ||
          _locationController.text != widget.memory.location ||
          _descriptionController.text != widget.memory.description;
          
        if (hasChanges) {
          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Discard Changes?'),
              content: const Text('You have unsaved changes. Are you sure you want to leave without saving?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Discard'),
                ),
              ],
            ),
          );
          return shouldExit ?? false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        appBar: AppBar(
          title: const Text(
            "Edit Memory",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _isDeleting ? null : _showDeleteConfirmation,
            ),
          ],
          elevation: 0,
          backgroundColor: const Color(0xFFF7F7F7),
        ),
        body: _isDeleting
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF04514A)))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Image Preview
                    GestureDetector(
                      onTap: selectedImageUrls.isEmpty ? _pickImage : null,
                      child: Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: selectedImageUrls.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: _buildImageWidget(selectedImageUrls.first),
                              )
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.image, color: Colors.grey[500], size: 50),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Add Cover Image",
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),

                    // Image Gallery
                    if (selectedImageUrls.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: selectedImageUrls.length + 1, // +1 for the add button
                          itemBuilder: (context, index) {
                            // Add button at the end
                            if (index == selectedImageUrls.length) {
                              return _buildAddImageButton();
                            }

                            // Image thumbnail
                            return _buildImageThumbnail(selectedImageUrls[index], index);
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    // Add Image Button
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _pickImage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB8D8D0),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        ),
                        icon: const Icon(Icons.add_photo_alternate),
                        label: const Text("Add Image"),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Title
                    const Text("Title", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildTextField(_titleController, "Enter title"),

                    const SizedBox(height: 20),

                    // Location
                    const Text("Location", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildTextField(_locationController, "Enter location"),

                    const SizedBox(height: 20),

                    // Description
                    const Text("Description", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildTextField(_descriptionController, "Enter description", maxLines: 5),

                    const SizedBox(height: 40),

                    // Update Button
                    Center(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _updateMemory,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF04514A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text("Update", style: TextStyle(fontSize: 18)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          filled: true,
          fillColor: Colors.grey[200],
          hintText: hint,
        ),
      ),
    );
  }
}