import 'dart:async';
import 'package:flutter/material.dart';
import 'services/movie_service.dart';  
import 'models/movie.dart';  
import 'screens/movie_detail_screen.dart';          
void main() {
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineMate',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
        ),
      home: const MyHomePage(title: 'CineMate'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Movie> movies = [];
  List<Movie> filteredMovies = [];  // For search results
  bool isLoading = false;
  String error = '';
  bool isSearching = false;         // Search mode flag
  TextEditingController searchController = TextEditingController();  // Search controller
  List<String> searchHistory = [];
  Timer? _searchDebounceTimer;  // ← Debounce timer 



Future<void> _fetchMovies() async {
  setState(() {
    isLoading = true;
    error = '';
  });

  try {
    final fetchedMovies = await MovieService.fetchPopularMovies();
    setState(() {
      movies = fetchedMovies;
      filteredMovies = fetchedMovies;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Loaded ${movies.length} movies'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    
  } catch (e) {
    setState(() {
      error = 'Failed to load movies: $e';
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('❌ Could not load movies'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
    
  } finally {
    setState(() {
      isLoading = false;
    });
  }
}  

// SEARCH FUNCTIONS 
void _toggleSearch() {
  setState(() {
    isSearching = !isSearching;
    if (!isSearching) {
      filteredMovies = movies;
      searchController.clear();
    }
  });
}

void _performSearch(String query) {
    _searchDebounceTimer?.cancel();
     _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
       if (query.isNotEmpty && !searchHistory.contains(query)) {
    setState(() {
      searchHistory.add(query);
      if (searchHistory.length > 5) searchHistory.removeAt(0);
    });
  } 
     });

  final searchQuery = query.toLowerCase();
  setState(() {
    filteredMovies = movies.where((movie) {
      return movie.title.toLowerCase().contains(searchQuery) ||
             movie.overview.toLowerCase().contains(searchQuery);
    }).toList();
  });
}

// SearchSuggestions method

void showSearchSuggestions(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (context) => Container(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: searchHistory.map((query) {
          return ListTile(
            leading: Icon(Icons.history),
            title: Text(query),
            onTap: () {
              searchController.text = query;
              _performSearch(query);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    ),
  );
}

TextSpan _highlightSearchMatch(String text, String query) {
  if (query.isEmpty) {
    return TextSpan(
      text: text,
      style: const TextStyle(
        color: Colors.black,  
        fontWeight: FontWeight.bold,
      ),
    );
  }
  
  final matches = text.toLowerCase().indexOf(query.toLowerCase());
  if (matches == -1) {
    return TextSpan(
      text: text,
      style: const TextStyle(
        color: Colors.black,  
        fontWeight: FontWeight.bold,
      ),
    );
  }
  
  return TextSpan(
    children: [
      TextSpan(
        text: text.substring(0, matches),
        style: const TextStyle(
          color: Colors.black, 
          fontWeight: FontWeight.normal,
        ),
      ),
      TextSpan(
        text: text.substring(matches, matches + query.length),
        style: const TextStyle(
          backgroundColor: Colors.yellow,  // yellow highlight
          color: Colors.black, 
          fontWeight: FontWeight.bold,
        ),
      ),
      TextSpan(
        text: text.substring(matches + query.length),
        style: const TextStyle(
          color: Colors.black,  
          fontWeight: FontWeight.normal,
        ),
      ),
    ],
  );
}
  @override
  void initState() {
    super.initState();
    // Load movies when app starts
    _fetchMovies();
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: isSearching
          ? Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search Field
                  TextField(
                    controller: searchController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Search movies...',
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.grey[600]),
                              onPressed: () {
                                searchController.clear();
                                _performSearch('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(color: Colors.grey),
                    onChanged: _performSearch,
                    onTap: () {
                      if (searchHistory.isNotEmpty) {
                        showSearchSuggestions(context);
                      }
                    },
                  ),
                  // Results Count 
                  if (filteredMovies.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0),
                      child: Text(
                        '${filteredMovies.length} results',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                ],
              ),
            )
          : const Text('CineMate 🎬'),
      actions: [
        IconButton(
          icon: Icon(isSearching ? Icons.close : Icons.search),
          onPressed: _toggleSearch,
        ),
        if (!isSearching)
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchMovies,
          ),
      ],
    ),
    body: _buildBody(),
    floatingActionButton: FloatingActionButton(
      onPressed: _fetchMovies,
      tooltip: 'Refresh',
      child: const Icon(Icons.refresh),
    ),
  );
}

  Widget _buildBody() {
  if (isLoading) {
    return const Center(child: CircularProgressIndicator());
  }

  if (error.isNotEmpty) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Error: $error', style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _fetchMovies,
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

 if (filteredMovies.isEmpty) {  
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isSearching ? Icons.search_off : Icons.movie_outlined,
          size: 60,
          color: Colors.grey,
        ),
        const SizedBox(height: 16),
        Text(
          isSearching
              ? 'No movies found for "${searchController.text}"'
              : 'No movies loaded',
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
        if (!isSearching) ...[
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _fetchMovies,
            child: const Text('Load Movies'),
          ),
        ],
      ],
    ),
  );
}
  return RefreshIndicator(
    onRefresh: _fetchMovies,
    child: ListView.builder(
      itemCount: filteredMovies.length,
      itemBuilder: (context, index) {
        final movie = filteredMovies[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: SizedBox(
              width: 50,
              height: 75,
              child: movie.posterUrl.isNotEmpty
                  ? Image.network(
                      movie.posterUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.movie, color: Colors.grey);
                      },
                    )
                  : const Icon(Icons.movie, color: Colors.grey),
            ),
            title: RichText(
              text: _highlightSearchMatch(
                movie.title, 
                searchController.text,
                ),
              ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(movie.ratingWithStar),
                Text(movie.releaseDate.isNotEmpty
                    ? 'Released: ${movie.releaseDate}'
                    : 'Coming soon'),
              ],
            ),
            trailing: IconButton(
              icon: Icon(
                Icons.favorite_border,
                color: Colors.red[300],
              ),
              onPressed: () {
                print('Favorited: ${movie.title}');
              },
            ),
            contentPadding: const EdgeInsets.all(12),
            onTap: () {
              // NAVIGATION 
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MovieDetailScreen(movie: movie),
                ),
              );
            },
          ),
        );
      },
    ),
  );
}

@override
void dispose() {
  searchController.dispose();  // Clean up the controller
  super.dispose();
}
}