class Seat {
  final String id;
  final bool isBooked;

  Seat({required this.id, required this.isBooked});

  factory Seat.fromJson(Map<String, dynamic> json) {
    // Debugging: Print jika perlu untuk melihat apa yang dikirim server
    // print("Data dari C#: $json");

    return Seat(
      id: json['id']?.toString() ?? "??",
      // Cek apakah isBooked itu boolean, atau angka 1/0
      isBooked: json['isBooked'] is bool
          ? json['isBooked']
          : (json['isBooked'] == 1 || json['isBooked'] == "true"),
    );
  }
}