import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../cubit/stories_cubit.dart';
import '../cubit/stories_state.dart';

class StoryUploadDialog extends StatefulWidget {
  const StoryUploadDialog({super.key});

  @override
  State<StoryUploadDialog> createState() => _StoryUploadDialogState();
}

class _StoryUploadDialogState extends State<StoryUploadDialog> {
  XFile? _selectedFile; // Changed to XFile for web compatibility
  String _mediaType = 'image';
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<StoriesCubit, StoriesState>(
      listener: (context, state) {
        if (state is StoryUploadSuccess) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Story uploaded successfully!')),
          );
        } else if (state is StoryUploadError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        } else if (state is StoriesUploading) {
          setState(() {
            _isUploading = true;
          });
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Upload Story',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed:
                        _isUploading ? null : () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Preview or Picker Button
              if (_selectedFile != null)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 300,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey[200],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _mediaType == 'image'
                            ? _buildImagePreview()
                            : Container(
                                color: Colors.grey[300],
                                child: const Icon(
                                  Icons.videocam,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                              ),
                      ),
                    ),
                    if (!_isUploading)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              _selectedFile = null;
                            });
                          },
                        ),
                      ),
                  ],
                )
              else
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_photo_alternate,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text(
                        'Select a photo or video',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _pickMedia(isVideo: false),
                            icon: const Icon(Icons.image),
                            label: const Text('Photo'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () => _pickMedia(isVideo: true),
                            icon: const Icon(Icons.videocam),
                            label: const Text('Video'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Upload Progress
              if (_isUploading)
                const Column(
                  children: [
                    LinearProgressIndicator(),
                    SizedBox(height: 8),
                    Text('Uploading...', style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 16),
                  ],
                ),

              // Upload Button
              ElevatedButton(
                onPressed:
                    _selectedFile == null || _isUploading ? null : _uploadStory,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isUploading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Upload Story',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Build image preview widget (web-compatible)
  Widget _buildImagePreview() {
    if (_selectedFile == null) return const SizedBox.shrink();

    if (kIsWeb) {
      // For web, use Image.network with the file path
      return Image.network(
        _selectedFile!.path,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          // Fallback: Show icon if image can't load
          return Container(
            color: Colors.grey[300],
            child: const Icon(Icons.image, size: 64, color: Colors.grey),
          );
        },
      );
    } else {
      // For mobile/desktop, use Image.file
      return Image.file(
        File(_selectedFile!.path),
        fit: BoxFit.cover,
        width: double.infinity,
      );
    }
  }

  Future<void> _pickMedia({required bool isVideo}) async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (file != null) {
      setState(() {
        _selectedFile = file; // Store XFile directly
        _mediaType = isVideo ? 'video' : 'image';
      });
    }
  }

  Future<void> _uploadStory() async {
    if (_selectedFile == null) return;

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('You must be logged in to upload a story')),
      );
      return;
    }

    // Convert XFile to File for upload
    final file = File(_selectedFile!.path);

    context.read<StoriesCubit>().upload(
          mediaFile: file,
          userId: userId,
          mediaType: _mediaType,
        );
  }
}
