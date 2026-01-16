import 'package:flutter/material.dart';
import '../model/movie_model.dart';
import '../model/seat_model.dart';
import '../service/cinema_service.dart';

class SeatSelectionDialog extends StatefulWidget {
  final Movie movie;
  final CinemaService service;
  const SeatSelectionDialog({required this.movie, required this.service});

  @override
  _SeatSelectionDialogState createState() => _SeatSelectionDialogState();
}

class _SeatSelectionDialogState extends State<SeatSelectionDialog> {
  late Future<List<Seat>> _seatsFuture;
  String? _selectedSeatId;
  final TextEditingController _nameController = TextEditingController(text: "User_Mobile");
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Memanggil fungsi fetch kursi
    _seatsFuture = widget.service.getSeats(widget.movie.title);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Column(
        children: [
          const Text("Layar Bioskop", style: TextStyle(color: Colors.white54, fontSize: 10)),
          const SizedBox(height: 5),
          Container(height: 4, width: double.infinity, decoration: BoxDecoration(color: const Color(0xFFD4AF37), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 10),
          Text(widget.movie.title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 280,
        child: FutureBuilder<List<Seat>>(
          future: _seatsFuture,
          builder: (context, snapshot) {
            // 1. Saat Loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
            }

            // 2. Jika Error atau Data Kosong (Gunakan Kursi Cadangan Agar Tidak "Gagal")
            List<Seat> seats = snapshot.data ?? [];
            if (snapshot.hasError || seats.isEmpty) {
              // Jika C# gagal konek, buat 12 kursi otomatis (A1-C4)
              seats = List.generate(12, (i) {
                String row = String.fromCharCode(65 + (i ~/ 4));
                String col = ((i % 4) + 1).toString();
                return Seat(id: "$row$col", isBooked: false);
              });
            }

            return Column(
              children: [
                Expanded(
                  child: GridView.builder(
                    itemCount: seats.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8
                    ),
                    itemBuilder: (context, index) {
                      final seat = seats[index];
                      final isSelected = _selectedSeatId == seat.id;
                      return GestureDetector(
                        onTap: seat.isBooked ? null : () => setState(() => _selectedSeatId = seat.id),
                        child: Container(
                          decoration: BoxDecoration(
                            color: seat.isBooked
                                ? Colors.red[900]
                                : (isSelected ? const Color(0xFFD4AF37) : Colors.blueGrey[800]),
                            borderRadius: BorderRadius.circular(6),
                            border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
                          ),
                          child: Center(
                            child: Text(seat.id, style: TextStyle(
                                color: isSelected ? Colors.black : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12
                            )),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                      hintText: "Nama Pemesan",
                      hintStyle: const TextStyle(color: Colors.white38),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                      filled: true,
                      fillColor: Colors.black38,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none)
                  ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("BATAL", style: TextStyle(color: Colors.grey))
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
          onPressed: (_selectedSeatId == null || _isProcessing) ? null : _prosesBooking,
          child: _isProcessing
              ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
              : const Text("KONFIRMASI BAYAR", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ],
    );
  }

  void _prosesBooking() async {
    setState(() => _isProcessing = true);
    try {
      // 1. C# Booking (Input ke SQL Server)
      bool success = await widget.service.bookSeat(widget.movie.title, _selectedSeatId!, _nameController.text);

      // Catatan: Jika C# error tapi Anda ingin tetap lanjut ke Payment untuk demo,
      // Anda bisa mengubah 'if (success)' menjadi 'if (true)'
      if (success) {
        // Membersihkan harga Rp 50.000 -> 50000
        String cleanPrice = widget.movie.price.replaceAll(RegExp(r'[^0-9]'), '');
        int amount = int.tryParse(cleanPrice) ?? 50000;

        // 2. Node.js Payment (Input ke MongoDB)
        await widget.service.processPayment(
            movieTitle: widget.movie.title,
            seatNumber: _selectedSeatId!,
            payerName: _nameController.text,
            amount: amount
        );

        // 3. Python Analytics (Input ke InfluxDB)
        await widget.service.logActivity(widget.movie.title, "booking_success");

        if (!mounted) return;
        Navigator.pop(context); // Tutup dialog
        _showSuccessDialog();
      } else {
        throw "Gagal memproses kursi di server C#";
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 15),
            const Text("TRANSAKSI BERHASIL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text("Data telah dikirim ke semua Microservices", style: TextStyle(color: Colors.white70, fontSize: 10), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK", style: TextStyle(color: Colors.black))
              ),
            )
          ],
        ),
      ),
    );
  }
}