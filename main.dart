import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const GameApp());

// =========================================================================
// 1. MODELO DE DADOS (GAME MODEL)
// =========================================================================
class Game {
  final int id;
  final String name;
  final String backgroundImage;
  final double rating;
  final String released;
  final List<String> genres;

  Game({
    required this.id,
    required this.name,
    required this.backgroundImage,
    required this.rating,
    required this.released,
    required this.genres,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    // Mapeia e traduz os gêneros vindos da API
    List<String> genresList = [];
    if (json['genres'] != null) {
      for (var g in json['genres']) {
        String nameEn = g['name'] ?? '';
        genresList.add(_translateGenre(nameEn));
      }
    }

    return Game(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Jogo sem nome',
      backgroundImage:
          json['background_image'] ??
          'https://via.placeholder.com/400x200?text=Sem+Imagem',
      rating: (json['rating'] ?? 0).toDouble(),
      released: json['released'] ?? 'N/A',
      genres: genresList,
    );
  }

  // Função auxiliar para traduzir os principais gêneros para PT-BR
  static String _translateGenre(String genre) {
    switch (genre.toLowerCase()) {
      case 'action':
        return 'Ação';
      case 'adventure':
        return 'Aventura';
      case 'rpg':
        return 'RPG';
      case 'shooter':
        return 'Tiro';
      case 'strategy':
        return 'Estratégia';
      case 'indie':
        return 'Indie';
      case 'puzzle':
        return 'Quebra-cabeça';
      case 'racing':
        return 'Corrida';
      case 'sports':
        return 'Esportes';
      case 'simulation':
        return 'Simulação';
      case 'arcade':
        return 'Arcade';
      case 'fighting':
        return 'Luta';
      case 'platformer':
        return 'Plataforma';
      case 'massively multiplayer':
        return 'MMO';
      case 'family':
        return 'Família';
      default:
        return genre; // Mantém o original caso não esteja na lista
    }
  }

  // Formata a data de AAAA-MM-DD para DD/MM/AAAA
  String get formattedReleaseDate {
    if (released == 'N/A' || !released.contains('-')) return 'N/A';
    try {
      final partes = released.split('-');
      if (partes.length == 3) {
        return '${partes[2]}/${partes[1]}/${partes[0]}';
      }
    } catch (_) {}
    return released;
  }
}

// =========================================================================
// 2. SERVIÇO DA API (GAME API)
// =========================================================================
class GameApi {
  static const String _apiKey = '65933a33543441c7bf098a77d371e26b';
  static const String _baseUrl = 'https://api.rawg.io/api';

  static Future<List<Game>> fetchGames({String query = ''}) async {
    String urlString = '$_baseUrl/games?key=$_apiKey';

    if (query.isNotEmpty) {
      urlString += '&search=$query';
    }

    final url = Uri.parse(urlString);

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List gamesJson = data['results'];
        return gamesJson.map((json) => Game.fromJson(json)).toList();
      } else {
        throw Exception('Falha ao carregar jogos.');
      }
    } catch (e) {
      throw Exception('Erro de rede: $e');
    }
  }
}

// =========================================================================
// 3. INTERFACE E APLICATIVO (UI)
// =========================================================================
class GameApp extends StatelessWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'app_games', // Nome do aplicativo alterado aqui interno
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardTheme: const CardThemeData(color: Color(0xFF1E1E1E)),
      ),
      home: const GamesDashboard(),
    );
  }
}

class GamesDashboard extends StatefulWidget {
  const GamesDashboard({super.key});

  @override
  State<GamesDashboard> createState() => _GamesDashboardState();
}

class _GamesDashboardState extends State<GamesDashboard> {
  late Future<List<Game>> _gamesFuture;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _gamesFuture = GameApi.fetchGames();
  }

  void _searchGames() {
    setState(() {
      _gamesFuture = GameApi.fetchGames(query: _searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Jogos'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1F1F1F),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Digite o nome do jogo...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.purpleAccent,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _searchGames();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
              ),
              onSubmitted: (_) => _searchGames(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Game>>(
              future: _gamesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.purple),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Erro: ${snapshot.error}',
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                } else if (snapshot.hasData) {
                  final games = snapshot.data!;

                  if (games.isEmpty) {
                    return const Center(
                      child: Text('Nenhum jogo encontrado com esse nome.'),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.0,
                          mainAxisSpacing: 12.0,
                          childAspectRatio:
                              0.68, // Ajustado para caber as novas informações
                        ),
                    itemCount: games.length,
                    itemBuilder: (context, index) {
                      final game = games[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Image.network(
                                game.backgroundImage,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Center(
                                      child: Icon(Icons.broken_image, size: 40),
                                    ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    game.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // GÊNEROS DO JOGO
                                  Text(
                                    game.genres.isEmpty
                                        ? 'Gênero: N/A'
                                        : game.genres.join(', '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.purpleAccent,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // DATA DE LANÇAMENTO FORMATADA (DD/MM/AAAA)
                                      Text(
                                        game.formattedReleaseDate,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.star,
                                            color: Colors.amber,
                                            size: 14,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            game.rating.toStringAsFixed(1),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }
                return const Center(child: Text('Nenhum jogo encontrado.'));
              },
            ),
          ),
        ],
      ),
    );
  }
}
