import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // WAJIB: Import ini
import '../model/movie_model.dart';
import '../model/seat_model.dart';
import '../service/cinema_service.dart';
import 'payment_history_page.dart';
import 'analytics_page.dart';
import 'admin_movie_page.dart';
import '../view/login_page.dart'; // Import login untuk fitur logout (opsional)

class CinemaHomePage extends StatefulWidget {
  const CinemaHomePage({Key? key}) : super(key: key);

  @override
  _CinemaHomePageState createState() => _CinemaHomePageState();
}

class _CinemaHomePageState extends State<CinemaHomePage> {
  final CinemaService _service = CinemaService();
  late Future<List<Movie>> _moviesFuture;

  // Variabel untuk menyimpan role user saat ini
  String _userRole = "pengunjung";

  @override
  void initState() {
    super.initState();
    _checkRole(); // Cek role saat halaman dibuka
    _refreshMovies();
    _service.logActivity("Main Menu", "app_open");
  }

  // --- FUNGSI CEK ROLE ---
  void _checkRole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      // Ambil role, jika kosong anggap pengunjung
      _userRole = prefs.getString('role') ?? "pengunjung";
    });
  }

  // --- FUNGSI LOGOUT (OPSIONAL) ---
  void _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Hapus sesi
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _refreshMovies() {
    setState(() {
      _moviesFuture = _service.fetchMovies();
    });
  }

  void _showVisualBookingDialog(BuildContext context, Movie movie) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => SeatSelectionDialog(movie: movie, service: _service),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          "XXI CINEMA SYSTEM",
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        // --- TOMBOL LOGOUT DI KIRI (OPSIONAL) ---
        leading: IconButton(
          icon: const Icon(Icons.logout, color: Colors.white54),
          onPressed: _logout,
          tooltip: "Logout",
        ),
        actions: [
          // --- LOGIKA UTAMA: TOMBOL SETTINGS HANYA UNTUK ADMIN ---
          if (_userRole == 'admin')
            IconButton(
              icon: const Icon(Icons.settings, color: Color(0xFFD4AF37)),
              tooltip: "Manage Movies (Admin Only)",
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AdminMoviePage()),
                );
                _refreshMovies(); // Refresh data setelah kembali dari admin
              },
            ),

          // Tombol History & Analytics tetap ada untuk semua (atau bisa dibatasi juga)
          IconButton(
            icon: const Icon(Icons.history, color: Color(0xFFD4AF37)),
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PaymentHistoryPage()),
                ),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart, color: Color(0xFFD4AF37)),
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AnalyticsPage()),
                ),
          ),
        ],
      ),
      body: FutureBuilder<List<Movie>>(
        future: _moviesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "Tidak ada film.",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.60,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: snapshot.data!.length,
            itemBuilder:
                (context, index) => _buildMovieCard(snapshot.data![index]),
          );
        },
      ),
    );
  }

  Widget _buildMovieCard(Movie movie) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => MovieDetailPage(
                  movie: movie,
                  onBookPressed: () {
                    Navigator.pop(context);
                    _showVisualBookingDialog(context, movie);
                  },
                ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 5,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: const BoxDecoration(
                color: Color(0xFFD4AF37),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Text(
                movie.genre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
            const Expanded(
              child: Icon(Icons.movie_filter, size: 60, color: Colors.white24),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Rp ${movie.price}",
                        style: const TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        movie.schedule,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                      ),
                      onPressed: () {
                        _service.logActivity(movie.title, "click_pilih_kursi");
                        _showVisualBookingDialog(context, movie);
                      },
                      child: const Text(
                        "PILIH KURSI",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// --- NEW PAGE: HALAMAN DETAIL MOVIE ---
class MovieDetailPage extends StatelessWidget {
  final Movie movie;
  final VoidCallback onBookPressed;

  const MovieDetailPage({
    Key? key,
    required this.movie,
    required this.onBookPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFD4AF37)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Gambar Poster Besar (Placeholder)
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
                image: const DecorationImage(
                  // Ganti dengan NetworkImage jika ada URL gambar di model
                  image: AssetImage('assets/placeholder_movie.jpg'),
                  fit: BoxFit.cover,
                  opacity: 0.5, // Gelapkan sedikit agar teks terbaca
                ),
              ),
              child: const Center(
                child: Icon(Icons.movie, size: 100, color: Colors.white24),
              ),
            ),

            // 2. Informasi Detail
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4AF37),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          movie.genre,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Row(
                        children: const [
                          Icon(Icons.star, color: Colors.yellow, size: 20),
                          SizedBox(width: 5),
                          Text(
                            "4.8 / 5.0",
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        color: Colors.grey,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        "120 Menit",
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(width: 20),
                      const Icon(
                        Icons.calendar_today,
                        color: Colors.grey,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        movie.schedule,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    "Sinopsis",
                    style: TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Ini adalah deskripsi film. Film ini menceritakan petualangan yang sangat seru dan menegangkan. "
                    "Anda harus menontonnya di bioskop untuk merasakan pengalaman audio visual yang luar biasa. "
                    "(Deskripsi ini adalah dummy karena data detail belum tersedia di database).",
                    style: TextStyle(color: Colors.white70, height: 1.5),
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Pemeran",
                    style: TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Actor 1, Actor 2, Actress A, Director X",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        color: const Color(0xFF1E1E1E),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Harga Tiket", style: TextStyle(color: Colors.grey)),
                Text(
                  "Rp ${movie.price}",
                  style: const TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: onBookPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              child: const Text(
                "BELI TIKET",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- DIALOG SECTION (SeatSelectionDialog) ---
// (Paste ulang kode SeatSelectionDialog yang Yang Mulia punya di sini,
//  karena bagian itu tidak perlu diubah).
class SeatSelectionDialog extends StatefulWidget {
  final Movie movie;
  final CinemaService service;
  const SeatSelectionDialog({
    Key? key,
    required this.movie,
    required this.service,
  }) : super(key: key);

  @override
  _SeatSelectionDialogState createState() => _SeatSelectionDialogState();
}

class _SeatSelectionDialogState extends State<SeatSelectionDialog> {
  late Future<List<Seat>> _seatsFuture;
  String? _selectedSeatId;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _seatsFuture = widget.service.getSeats(widget.movie.title);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2C2C2C),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Column(
        children: [
          const Text(
            "Layar Bioskop",
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            height: 4,
            width: 150,
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            widget.movie.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Harga Tiket: Rp ${widget.movie.price}",
            style: const TextStyle(color: Colors.yellowAccent, fontSize: 12),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 250,
              width: 300,
              child: FutureBuilder<List<Seat>>(
                future: _seatsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFD4AF37),
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        "Error: ${snapshot.error}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red, fontSize: 10),
                      ),
                    );
                  }
                  final seats = snapshot.data ?? [];
                  if (seats.isEmpty) {
                    return const Center(
                      child: Text(
                        "Gagal Sinkronisasi Kursi",
                        style: TextStyle(color: Colors.orange, fontSize: 12),
                      ),
                    );
                  }
                  return GridView.builder(
                    itemCount: seats.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) {
                      final seat = seats[index];
                      final isSelected = _selectedSeatId == seat.id;
                      return GestureDetector(
                        onTap:
                            seat.isBooked
                                ? null
                                : () => setState(
                                  () =>
                                      _selectedSeatId =
                                          isSelected ? null : seat.id,
                                ),
                        child: Container(
                          decoration: BoxDecoration(
                            color:
                                seat.isBooked
                                    ? Colors.red[900]
                                    : (isSelected
                                        ? const Color(0xFFD4AF37)
                                        : Colors.grey[700]),
                            borderRadius: BorderRadius.circular(6),
                            border:
                                isSelected
                                    ? Border.all(color: Colors.white, width: 2)
                                    : null,
                          ),
                          child: Center(
                            child: Text(
                              seat.id,
                              style: TextStyle(
                                color: isSelected ? Colors.black : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Nama Pemesan",
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: Colors.black38,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Bayar (Rp)",
                labelStyle: const TextStyle(color: Colors.white70),
                hintText: "Masukkan nominal pembayaran",
                hintStyle: const TextStyle(color: Colors.white30),
                filled: true,
                fillColor: Colors.black38,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            if (_isProcessing)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: LinearProgressIndicator(color: Color(0xFFD4AF37)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("BATAL", style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
          ),
          onPressed: _isProcessing ? null : _prosesBooking,
          child: const Text(
            "BAYAR & PESAN",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  void _prosesBooking() async {
    // ... (LOGIKA BOOKING SAMA SEPERTI SEBELUMNYA) ...
    if (_selectedSeatId == null ||
        _nameController.text.isEmpty ||
        _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mohon lengkapi Kursi, Nama, dan Nominal Bayar!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    String cleanPriceString = widget.movie.price.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    int ticketPrice = int.tryParse(cleanPriceString) ?? 0;
    int inputPayment = int.tryParse(_amountController.text) ?? 0;

    if (inputPayment < ticketPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Pembayaran Gagal! Uang kurang Rp ${ticketPrice - inputPayment}",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);
    try {
      bool success = await widget.service.bookSeat(
        widget.movie.title,
        _selectedSeatId!,
        _nameController.text,
      );
      if (success) {
        await widget.service.processPayment(
          movieTitle: widget.movie.title,
          seatNumber: _selectedSeatId!,
          payerName: _nameController.text,
          amount: inputPayment,
        );
        await widget.service.logActivity(
          widget.movie.title,
          "purchase_success",
        );
        if (!mounted) return;
        Navigator.pop(context);
        _showSuccessDialog(inputPayment, ticketPrice);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text("Gagal: $e")),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showSuccessDialog(int paid, int price) {
    int kembalian = paid - price;
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF2C2C2C),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 60),
                const SizedBox(height: 10),
                const Text(
                  "PEMBAYARAN SUKSES!",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Kursi $_selectedSeatId Terpesan",
                  style: const TextStyle(color: Colors.white70),
                ),
                const Divider(color: Colors.grey),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total:", style: TextStyle(color: Colors.white)),
                    Text(
                      "Rp $price",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Bayar:", style: TextStyle(color: Colors.white)),
                    Text(
                      "Rp $paid",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Kembalian:",
                      style: TextStyle(
                        color: Color(0xFFD4AF37),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Rp $kembalian",
                      style: const TextStyle(
                        color: Color(0xFFD4AF37),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                  ),
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
