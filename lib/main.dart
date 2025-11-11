import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PokemonApp());
}

/// ------------------------------------------------------------
/// MAIN APP
/// ------------------------------------------------------------
class PokemonApp extends StatelessWidget {
  const PokemonApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokémon Green Cards',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: const PokemonListPage(),
    );
  }
}

/// ------------------------------------------------------------
/// MODEL
/// ------------------------------------------------------------
class PokemonCard {
  final String id;
  final String name;
  final String imageUrl;

  PokemonCard({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  factory PokemonCard.fromJson(Map<String, dynamic> json) {
    return PokemonCard(
      id: json['id'],
      name: json['name'],
      imageUrl: json['images']?['small'] ?? '',
    );
  }
}

/// ------------------------------------------------------------
/// API SERVICE (with CORS proxy for web)
/// ------------------------------------------------------------
class PokemonApiService {
 // ✅ always accessible sample dataset (smaller & fast)
static const String apiUrl =
    'https://nawazchowdhury.github.io/pokemontcg/api.json';
  static Future<List<PokemonCard>> fetchCards() async {
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List list = data['data'];
      return list.map((e) => PokemonCard.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load Pokémon cards (HTTP ${response.statusCode})');
    }
  }
}

/// ------------------------------------------------------------
/// UI
/// ------------------------------------------------------------
class PokemonListPage extends StatefulWidget {
  const PokemonListPage({super.key});
  @override
  State<PokemonListPage> createState() => _PokemonListPageState();
}

class _PokemonListPageState extends State<PokemonListPage> {
  late Future<List<PokemonCard>> _cardsFuture;

  @override
  void initState() {
    super.initState();
    _cardsFuture = PokemonApiService.fetchCards();
  }

  void _showImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported, size: 100, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon Green Cards'),
        backgroundColor: Colors.green.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _cardsFuture = PokemonApiService.fetchCards();
              });
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF2F5E8),
      body: FutureBuilder<List<PokemonCard>>(
        future: _cardsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final cards = snapshot.data ?? [];
          if (cards.isEmpty) {
            return const Center(child: Text('No Pokémon found.'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 2 per row for better look on web
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.7,
            ),
            itemCount: cards.length,
            itemBuilder: (context, index) {
              final card = cards[index];
              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                elevation: 5,
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () => _showImage(context, card.imageUrl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(15),
                          ),
                          child: Image.network(
                            card.imageUrl,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_not_supported,
                                size: 60,
                                color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        card.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
