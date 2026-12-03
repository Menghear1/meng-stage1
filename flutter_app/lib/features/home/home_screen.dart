import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/services/backend_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BackendService _backend = BackendService();

  String? _videoName;
  String? _videoPath;
  String? _uploadStatus;

  bool _uploading = false;
  bool _uploadSuccess = false;

  Future<void> _pickVideo() async {
    if (_uploading) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
        withData: false,
      );

      if (!mounted || result == null || result.files.isEmpty) {
        return;
      }

      final picked = result.files.single;

      if (picked.path == null || picked.path!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'មិនអាចអានទីតាំងវីដេអូបានទេ។ សូមជ្រើសរើសវីដេអូម្តងទៀត។',
            ),
          ),
        );
        return;
      }

      setState(() {
        _videoName = picked.name;
        _videoPath = picked.path;
        _uploadStatus = null;
        _uploadSuccess = false;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('មិនអាចជ្រើសរើសវីដេអូបានទេ: $e'),
        ),
      );
    }
  }

  Future<void> _uploadVideo() async {
    if (_videoPath == null || _uploading) return;

    setState(() {
      _uploading = true;
      _uploadSuccess = false;
      _uploadStatus = 'កំពុងបញ្ជូនវីដេអូទៅ FastAPI Backend...';
    });

    try {
      final res = await _backend.uploadVideo(_videoPath!);

      if (!mounted) return;

      final sizeBytes = (res['size_bytes'] as num?)?.toDouble() ?? 0;
      final sizeMb = (sizeBytes / (1024 * 1024)).toStringAsFixed(2);
      final fileId = res['file_id']?.toString() ?? 'Unknown';

      setState(() {
        _uploadSuccess = true;
        _uploadStatus =
            'បញ្ជូនជោគជ័យ!\nFile ID: $fileId\nSize: $sizeMb MB';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('វីដេអូត្រូវបានបញ្ជូនជោគជ័យ!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _uploadSuccess = false;
        _uploadStatus = 'បញ្ជូនមិនបានសម្រេច:\n$e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _uploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mengបកប្រែរឿង',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.movie_creation_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF40316C),
                  Color(0xFF202B48),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Dubbing Studio',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'នាំចូលវីដេអូ ហើយរៀបចំការបកប្រែ និងសំឡេងនៅកន្លែងតែមួយ។',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ចាប់ផ្តើមគម្រោងថ្មី',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'ជំហានទី 1៖ ជ្រើសរើសវីដេអូពីទូរស័ព្ទ រួចបញ្ជូនទៅ Backend។',
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _uploading ? null : _pickVideo,
                      icon: const Icon(Icons.video_file),
                      label: const Text('ជ្រើសរើសវីដេអូ'),
                    ),
                  ),
                  if (_videoName != null) ...[
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.video_file,
                        color: Colors.green,
                        size: 30,
                      ),
                      title: Text(
                        _videoName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        _videoPath ?? 'Selected',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _uploading ? null : _uploadVideo,
                        icon: _uploading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.cloud_upload_outlined),
                        label: Text(
                          _uploading
                              ? 'កំពុងបញ្ជូន...'
                              : 'Upload Video to Backend',
                        ),
                      ),
                    ),
                    if (_uploading) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                    if (_uploadStatus != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _uploadSuccess
                              ? Colors.green.withValues(alpha: 0.10)
                              : Colors.orange.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: SelectableText(
                          _uploadStatus!,
                          style: TextStyle(
                            fontSize: 13,
                            color: _uploadSuccess
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _FeatureTile(
            icon: Icons.graphic_eq,
            title: 'AI Transcription',
            subtitle: 'នឹងបន្ថែមក្នុងដំណាក់កាលទី 2',
          ),
          const _FeatureTile(
            icon: Icons.translate,
            title: 'Translation',
            subtitle: 'នឹងបន្ថែមក្នុងដំណាក់កាលទី 2',
          ),
          const _FeatureTile(
            icon: Icons.record_voice_over,
            title: 'TTS & Voice Cloning',
            subtitle: 'នឹងបន្ថែមក្នុងដំណាក់កាលទី 3',
          ),
          const _FeatureTile(
            icon: Icons.subtitles,
            title: 'Subtitle & Audio Studio',
            subtitle: 'នឹងបន្ថែមក្នុងដំណាក់កាលទី 4',
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.lock_outline,
          size: 18,
        ),
      ),
    );
  }
}
