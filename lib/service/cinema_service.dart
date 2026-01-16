import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api/api_service.dart';
import '../model/movie_model.dart';
import '../model/seat_model.dart';

class CinemaService {
  // ================= MOVIE SERVICE (PHP - MySQL) =================

  Future<List<Movie>> fetchMovies() async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.movieServiceUrl));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => Movie.fromJson(e)).toList();
      } else {
        throw Exception("Gagal mengambil data film");
      }
    } catch (e) {
      throw Exception("Error Fetch Movies: $e");
    }
  }

  Future<bool> addMovie(Map<String, dynamic> movieData) async {
    final response = await http.post(
      Uri.parse(ApiConfig.movieServiceUrl),
      headers: {"Content-Type": "application/json"},
      body: json.encode(movieData),
    );
    return response.statusCode == 201 || response.statusCode == 200;
  }

  Future<bool> updateMovie(int id, Map<String, dynamic> movieData) async {
    final Map<String, dynamic> body = Map.from(movieData);
    body['id'] = id;

    final response = await http.put(
      Uri.parse("${ApiConfig.movieServiceUrl}?id=$id"),
      headers: {"Content-Type": "application/json"},
      body: json.encode(body),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteMovie(int id) async {
    final response = await http.delete(Uri.parse("${ApiConfig.movieServiceUrl}?id=$id"));
    return response.statusCode == 200;
  }

  // ================= BOOKING SERVICE (C# - SQL Server) =================

  Future<List<Seat>> getSeats(String movieTitle) async {
    final encodedTitle = Uri.encodeComponent(movieTitle.trim());
    final url = Uri.parse("${ApiConfig.bookingServiceUrl}/seats/$encodedTitle");

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        List data = json.decode(response.body);

        // JIKA KOSONG, KITA PAKSA GENERATE DARI FLUTTER SEBAGAI BACKUP
        if (data.isEmpty) {
          print("Film Baru: Menghasilkan 16 kursi otomatis untuk $movieTitle...");
          await _generateDefaultSeats(movieTitle);

          // Ambil ulang data
          final retryResponse = await http.get(url);
          data = json.decode(retryResponse.body);
        }
        return data.map((item) => Seat.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print("Error getSeats: $e");
      return [];
    }
  }

  // MODIFIKASI: Ditambah menjadi 16 kursi (A1-D4)
  Future<void> _generateDefaultSeats(String movieTitle) async {
    List<Future> requests = [];

    // Menggunakan 16 kursi (4x4)
    for (int i = 0; i < 16; i++) {
      String row = String.fromCharCode(65 + (i ~/ 4)); // A, B, C, D
      String col = ((i % 4) + 1).toString(); // 1, 2, 3, 4
      String seatId = "$row$col";

      requests.add(
          http.post(
            Uri.parse("${ApiConfig.bookingServiceUrl}/api/booking"),
            headers: {"Content-Type": "application/json"},
            body: json.encode({
              "movie": movieTitle.trim(),
              "seat": seatId,
              "user": "SYSTEM_INIT"
            }),
          )
      );
    }
    await Future.wait(requests);
  }

  Future<bool> bookSeat(String movie, String seat, String name) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.bookingServiceUrl}/api/booking"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "movie": movie.trim(),
        "seat": seat,
        "user": name
      }),
    );
    return response.statusCode == 200;
  }

  // ================= PAYMENT SERVICE (Node.js - MongoDB) =================

  Future<void> processPayment({
    required String movieTitle,
    required String seatNumber,
    required String payerName,
    required int amount
  }) async {
    try {
      await http.post(
        Uri.parse("${ApiConfig.paymentServiceUrl}/pay"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "order_id": "ORD-${DateTime.now().millisecondsSinceEpoch}",
          "movie_title": movieTitle,
          "seat_number": seatNumber,
          "payer_name": payerName,
          "amount": amount,
        }),
      );
    } catch (e) {
      print("Error Payment: $e");
    }
  }

  Future<List<dynamic>> getPaymentHistory() async {
    try {
      final response = await http.get(Uri.parse("${ApiConfig.paymentServiceUrl}/history"));
      return response.statusCode == 200 ? json.decode(response.body) : [];
    } catch (e) {
      return [];
    }
  }

  // ================= ANALYTICS SERVICE (FastAPI/Python) =================

  Future<List<dynamic>> getAnalyticsStats() async {
    try {
      final response = await http.get(Uri.parse("${ApiConfig.analyticsServiceUrl}/stats"));
      return response.statusCode == 200 ? json.decode(response.body) : [];
    } catch (e) {
      return [];
    }
  }

  Future<void> logActivity(String movie, String action) async {
    try {
      await http.post(
        Uri.parse("${ApiConfig.analyticsServiceUrl}/log"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "movie": movie,
          "action": action,
          "timestamp": DateTime.now().toIso8601String()
        }),
      );
    } catch (e) {
      print("Error Logging: $e");
    }
  }
}