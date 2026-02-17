class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final double voteAverage;
  final String releaseDate;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    required this.voteAverage,
    required this.releaseDate,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'],
      overview: json['overview'],
      posterPath: json['poster_path'],
      voteAverage: (json['vote_average'] as num).toDouble(),
      releaseDate: json['release_date'] ?? '',
    );
  }

  // Medium size poster (for list view)
  String get posterUrl {
    if (posterPath == null || posterPath!.isEmpty) {
      return 'https://via.placeholder.com/500x750?text=No+Poster';
    }
    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }

  // Full size poster (for detail view)
  String get fullPosterUrl {
    if (posterPath == null || posterPath!.isEmpty) {
      return 'https://via.placeholder.com/500x750?text=No+Poster';
    }
    return 'https://image.tmdb.org/t/p/original$posterPath';
  }

  // Just the year (2025-12-17 → 2025)
  String get releaseYear {
    if (releaseDate.isEmpty) return '';
    final parts = releaseDate.split('-');
    return parts.isNotEmpty ? parts[0] : '';
  }

  // Clean rating (7.812 → "7.8/10")
  String get formattedRating {
    return '${voteAverage.toStringAsFixed(1)}/10';
  }

  // For list view: includes star emoji
  String get ratingWithStar {
    return '⭐ ${voteAverage.toStringAsFixed(1)}/10';
  }

  @override
  String toString() {
    return 'Movie(id: $id, title: $title, rating: $voteAverage)';
  }

String get runtime => '2h 42m';  

List<String> get genres {
  // Return some sample genres based on vote average
  if (voteAverage > 8.0) return ['Blockbuster', 'Award Winning'];
  if (voteAverage > 7.0) return ['Popular', 'Highly Rated'];
  return ['General', 'Entertainment'];
}

// Budget in millions (hardcoded)
String get budget => '\$${(id * 10).toString()}M';  // Fake budget based on ID
}