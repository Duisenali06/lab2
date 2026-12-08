import 'package:afisha/core/api/json_field_exception.dart';
import 'package:afisha/features/movies/movie_details.dart';
import 'package:afisha/features/movies/movie_summary.dart';
import 'package:flutter_test/flutter_test.dart';

/// A real OMDb answer for ?i=tt1375666 (shortened).
Map<String, Object?> inceptionJson() => {
  'Title': 'Inception',
  'Year': '2010',
  'Rated': 'PG-13',
  'Released': '16 Jul 2010',
  'Runtime': '148 min',
  'Genre': 'Action, Adventure, Sci-Fi',
  'Director': 'Christopher Nolan',
  'Actors': 'Leonardo DiCaprio, Joseph Gordon-Levitt, Elliot Page',
  'Plot': 'A thief who steals corporate secrets...',
  'Country': 'United States, United Kingdom',
  'Poster': 'https://m.media-amazon.com/images/M/x.jpg',
  'Ratings': [
    {'Source': 'Internet Movie Database', 'Value': '8.8/10'},
    {'Source': 'Rotten Tomatoes', 'Value': '87%'},
  ],
  'imdbRating': '8.8',
  'imdbVotes': '2,612,345',
  'imdbID': 'tt1375666',
  'Response': 'True',
};

void main() {
  group('MovieDetails.fromJson', () {
    test('parses OMDb text into Dart types', () {
      final movie = MovieDetails.fromJson(inceptionJson());
      expect(movie.id, 'tt1375666');
      expect(movie.released, DateTime(2010, 7, 16));
      expect(movie.runtimeMinutes, 148);
      expect(movie.runtimeLabel, '2 h 28 min');
      expect(movie.imdbRating, 8.8);
      expect(movie.imdbVotes, 2612345);
      expect(movie.genres, ['Action', 'Adventure', 'Sci-Fi']);
    });

    test('parses the nested Ratings array', () {
      final movie = MovieDetails.fromJson(inceptionJson());
      expect(movie.ratings, hasLength(2));
      expect(movie.ratings.last.source, 'Rotten Tomatoes');
      expect(movie.ratings.last.value, '87%');
    });

    test('"N/A" and missing fields become null or empty', () {
      final json = inceptionJson()
        ..['Rated'] = 'N/A'
        ..['Runtime'] = 'N/A'
        ..['imdbRating'] = 'N/A'
        ..remove('Ratings')
        ..remove('Plot');
      final movie = MovieDetails.fromJson(json);
      expect(movie.rated, isNull);
      expect(movie.runtimeMinutes, isNull);
      expect(movie.imdbRating, isNull);
      expect(movie.plot, isNull);
      expect(movie.ratings, isEmpty);
    });

    test('a wrong type names the field', () {
      final json = inceptionJson()..['Title'] = 42;
      expect(
        () => MovieDetails.fromJson(json),
        throwsA(
          isA<JsonFieldException>().having((e) => e.field, 'field', 'Title'),
        ),
      );
    });

    test('toJson → fromJson round-trips', () {
      final movie = MovieDetails.fromJson(inceptionJson());
      final again = MovieDetails.fromJson(movie.toJson());
      expect(again.toJson(), movie.toJson());
    });

    test('imdbUrl is an https link to the title', () {
      final movie = MovieDetails.fromJson(inceptionJson());
      expect(movie.imdbUrl.toString(), 'https://www.imdb.com/title/tt1375666/');
    });
  });

  group('MovieSummary.fromJson', () {
    test('parses a search row, "N/A" poster → null', () {
      final movie = MovieSummary.fromJson({
        'Title': 'The Matrix',
        'Year': '1999',
        'imdbID': 'tt0133093',
        'Type': 'movie',
        'Poster': 'N/A',
      });
      expect(movie.title, 'The Matrix');
      expect(movie.posterUrl, isNull);
      expect(MovieSummary.fromJson(movie.toJson()).toJson(), movie.toJson());
    });

    test('a wrong type names the field', () {
      expect(
        () => MovieSummary.fromJson({'Title': 'X', 'imdbID': 1}),
        throwsA(isA<JsonFieldException>()),
      );
    });
  });
}
