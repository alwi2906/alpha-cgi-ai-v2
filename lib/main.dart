
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

const String serverUrl =
    'https://alpha-cgi-ai-server.chunayah1.workers.dev';

void main() {
  runApp(const AlphaCgiApp());
}

class AlphaCgiApp extends StatelessWidget {
  const AlphaCgiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ALPHA CGI AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090B12),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final promptController = TextEditingController();
  final picker = ImagePicker();

  File? selectedImage;
  String? generatedImage;
  String selectedFeature = 'Text to Image';
  bool isGenerating = false;

  final List<Map<String, dynamic>> features = [
    {'name': 'Text to Image', 'icon': Icons.image_outlined},
    {'name': 'Photo to Image', 'icon': Icons.photo_camera_outlined},
    {'name': 'Image to Video', 'icon': Icons.movie_creation_outlined},
    {'name': 'AI Character', 'icon': Icons.face_retouching_natural},
    {'name': 'Text to Video', 'icon': Icons.video_library_outlined},
    {'name': 'AI Film Studio', 'icon': Icons.theaters_outlined},
  ];

  Future<void> pickImage() async {
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image != null && mounted) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> generateContent() async {
    final prompt = promptController.text.trim();

    if (prompt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan deskripsi terlebih dahulu.'),
        ),
      );
      return;
    }

    if (selectedFeature != 'Text to Image') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Saat ini fitur Text to Image yang sudah terhubung.',
          ),
        ),
      );
      return;
    }

    setState(() {
      isGenerating = true;
      generatedImage = null;
    });

    try {
      final response = await http.post(
        Uri.parse('$serverUrl/image'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'prompt': prompt,
        }),
      ).timeout(const Duration(seconds: 180));

      final data = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          data['success'] != true ||
          data['dataURI'] == null) {
        throw Exception(
          data['error'] ?? 'Gagal menghasilkan gambar.',
        );
      }

      if (!mounted) return;

      setState(() {
        generatedImage = data['dataURI'];
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isGenerating = false;
        });
      }
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  void dispose() {
    promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF090B12),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFFA78BFA)),
            SizedBox(width: 9),
            Text(
              'ALPHA CGI AI',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF38216E),
                      Color(0xFF151A35),
                      Color(0xFF101522),
                    ],
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CREATE YOUR CGI WORLD',
                      style: TextStyle(
                        color: Color(0xFFC4B5FD),
                        fontSize: 11,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Imagine it.\nCreate it with AI.',
                      style: TextStyle(
                        fontSize: 29,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Turn your ideas into cinematic CGI creations.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
              sectionTitle('Choose your creation'),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: features.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.65,
                ),
                itemBuilder: (context, index) {
                  final feature = features[index];
                  final isSelected =
                      selectedFeature == feature['name'];

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      setState(() {
                        selectedFeature = feature['name'];
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF292044)
                            : const Color(0xFF151925),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFA78BFA)
                              : const Color(0xFF292F40),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            feature['icon'] as IconData,
                            color: const Color(0xFFC4B5FD),
                            size: 25,
                          ),
                          const SizedBox(height: 9),
                          Text(
                            feature['name'] as String,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),
              sectionTitle('Describe your creation'),

              TextField(
                controller: promptController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Describe the CGI image you want...',
                  filled: true,
                  fillColor: const Color(0xFF151925),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Choose photo from gallery'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: const Color(0xFFC4B5FD),
                ),
              ),

              if (selectedImage != null) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(
                    selectedImage!,
                    height: 190,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ],

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed:
                      isGenerating ? null : generateContent,
                  icon: isGenerating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(
                    isGenerating
                        ? 'SEDANG MEMBUAT...'
                        : 'GENERATE WITH AI',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF7652D5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              if (generatedImage != null) ...[
                const SizedBox(height: 28),
                sectionTitle('Your AI Creation'),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    base64Decode(
                      generatedImage!.split(',').last,
                    ),
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Text(
                        'Gambar tidak dapat ditampilkan.',
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'ALPHA CGI AI • CREATIVE STUDIO',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
