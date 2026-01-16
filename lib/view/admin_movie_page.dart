import 'package:flutter/material.dart';
import 'package:uas_micro/view/login_page.dart';
import '../model/movie_model.dart';
import '../service/cinema_service.dart';

class AdminMoviePage extends StatefulWidget {
  @override
  _AdminMoviePageState createState() => _AdminMoviePageState();
}

class _AdminMoviePageState extends State<AdminMoviePage> {
  final CinemaService _service = CinemaService();
  final Color goldColor = const Color(0xFFD4AF37);

  void _refreshData() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          "MANAGE MOVIES",
          style: TextStyle(color: goldColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: goldColor),
        actions: [
          // Icon Tambah Movie
          IconButton(
            icon: Icon(Icons.add_box, color: goldColor, size: 30),
            onPressed: () => _showMovieForm(),
          ),

          // --- KODE TAMBAHAN: MENU PROFILE & LOGOUT ---
          PopupMenuButton<String>(
            icon: Icon(Icons.account_circle, color: goldColor, size: 30),
            onSelected: (String result) {
              if (result == 'logout') {
                _showLogoutConfirmation();
              }
            },
            itemBuilder:
                (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red),
                        SizedBox(width: 10),
                        Text(
                          'Logout',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: FutureBuilder<List<Movie>>(
        future: _service.fetchMovies(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator(color: goldColor));
          if (snapshot.hasError)
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: TextStyle(color: Colors.red),
              ),
            );
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return Center(
              child: Text("No Movies", style: TextStyle(color: Colors.white)),
            );

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final movie = snapshot.data![index];
              return Card(
                color: const Color(0xFF1E1E1E),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Icon(Icons.movie, color: goldColor),
                  title: Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    "${movie.genre} - Rp ${movie.price}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showMovieForm(movie: movie),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmDelete(movie.id),
                      ),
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

  // --- LOGIKA FORM MOVIE ---
  void _showMovieForm({Movie? movie}) {
    final titleCtrl = TextEditingController(text: movie?.title ?? "");
    final genreCtrl = TextEditingController(text: movie?.genre ?? "");
    final priceCtrl = TextEditingController(text: movie?.price ?? "");
    final scheduleCtrl = TextEditingController(
      text: movie?.schedule ?? "12:00, 15:00, 19:00",
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (BuildContext dialogContext) => AlertDialog(
            backgroundColor: const Color(0xFF2C2C2C),
            title: Text(
              movie == null ? "ADD NEW MOVIE" : "EDIT MOVIE",
              style: TextStyle(color: goldColor, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTextField(titleCtrl, "Movie Title"),
                  _buildTextField(genreCtrl, "Genre"),
                  _buildTextField(priceCtrl, "Price"),
                  _buildTextField(scheduleCtrl, "Schedules"),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  "CANCEL",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: goldColor),
                onPressed: () async {
                  if (titleCtrl.text.isEmpty) return;

                  final data = {
                    "title": titleCtrl.text,
                    "genre": genreCtrl.text,
                    "price": priceCtrl.text,
                    "schedule": scheduleCtrl.text,
                  };

                  bool success =
                      (movie == null)
                          ? await _service.addMovie(data)
                          : await _service.updateMovie(movie.id, data);

                  if (success) {
                    Navigator.pop(dialogContext);
                    _refreshData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Berhasil disimpan"),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Gagal menyimpan data"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text(
                  "SAVE",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: goldColor),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: goldColor),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
          ),
        ),
      ),
    );
  }

  // --- LOGIKA DELETE ---
  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF2C2C2C),
            title: const Text(
              "Delete Movie?",
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("NO"),
              ),
              TextButton(
                onPressed: () async {
                  if (await _service.deleteMovie(id)) {
                    Navigator.pop(context);
                    _refreshData();
                  }
                },
                child: const Text(
                  "YES, DELETE",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  // --- LOGIKA KONFIRMASI LOGOUT ---
  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C2C),
          title: const Text(
            "Konfirmasi Logout",
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            "Apakah Yang Mulia yakin ingin keluar aplikasi?",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text("Logout"),
              onPressed: () {
                Navigator.of(context).pop(); // Tutup Dialog

                // Arahkan ke LoginPage dan hapus semua rute sebelumnya
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                  (Route<dynamic> route) => false,
                );

                print("User telah logout dan diarahkan ke LoginPage");
              },
            ),
          ],
        );
      },
    );
  }
}
