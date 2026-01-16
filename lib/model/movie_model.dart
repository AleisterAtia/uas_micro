class Movie {
  final int id; // Ubah String ke int
  final String title;
  final String genre;
  final String price;
  final String schedule;

  Movie({
    required this.id,
    required this.title,
    required this.genre,
    required this.price,
    required this.schedule,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      // Konversi id ke int secara aman, apapun tipe datanya dari JSON
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      title: json['title'] ?? '',
      genre: json['genre'] ?? '',
      price: json['price'].toString().replaceAll('.00', ''),
      schedule: json['schedule'] ?? '',
    );
  }
}