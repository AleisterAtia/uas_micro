class ApiConfig {
  // GANTI IP INI SESUAI DEVICE (10.0.2.2 untuk Emulator, 192.168.x.x untuk HP Fisik)
  static const String hostIP = "localhost";

  // Base URLs berdasarkan Port di docker-compose.yml Yang Mulia
  static const String movieServiceUrl = "http://$hostIP:8001"; // PHP
  static const String bookingServiceUrl = "http://$hostIP:8002"; // C#
  static const String paymentServiceUrl = "http://$hostIP:8003"; // Node.js
  static const String analyticsServiceUrl = "http://$hostIP:8004"; // Python
  static const String authServiceUrl = "http://$hostIP:3001";
}