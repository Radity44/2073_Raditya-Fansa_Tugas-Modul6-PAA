import 'package:flutter/material.dart';
import 'package:tugaspaamodul6/models/booking_model.dart';
import 'package:tugaspaamodul6/services/booking_service.dart';
import 'package:tugaspaamodul6/widgets/loading_indicator.dart';

class AdminBookingScreen extends StatefulWidget {
  final bool isNested;
  const AdminBookingScreen({super.key, this.isNested = false});

  @override
  State<AdminBookingScreen> createState() => _AdminBookingScreenState();
}

class _AdminBookingScreenState extends State<AdminBookingScreen> {
  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final bookings = await BookingService.getAllBookings();
      if (mounted) {
        setState(() {
          _bookings = bookings;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(BookingModel booking, String newStatus) async {
    try {
      await BookingService.updateBookingStatus(booking.id!, newStatus);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status diubah menjadi $newStatus'), backgroundColor: Colors.green),
      );
      _fetchBookings(); // Refresh data
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'confirmed': return Colors.blue;
      case 'active': return Colors.green;
      case 'completed': return Colors.teal;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter bookings
    final activeBookings = _bookings.where((b) => b.status == 'pending' || b.status == 'confirmed' || b.status == 'active').toList();
    final historyBookings = _bookings.where((b) => b.status == 'completed' || b.status == 'cancelled').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Konfirmasi Booking'),
          backgroundColor: const Color(0xFF1A1A2E),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.blue,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Perlu Tindakan'),
              Tab(text: 'Riwayat'),
            ],
          ),
        ),
        body: _isLoading
            ? const LoadingIndicator(message: 'Memuat semua pemesanan...')
            : _errorMessage.isNotEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_errorMessage, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _fetchBookings, child: const Text('Coba Lagi')),
                      ],
                    ),
                  )
                : TabBarView(
                    children: [
                      _buildBookingList(activeBookings),
                      _buildBookingList(historyBookings),
                    ],
                  ),
      ),
    );
  }

  Widget _buildBookingList(List<BookingModel> bookingsList) {
    return RefreshIndicator(
      onRefresh: _fetchBookings,
      child: bookingsList.isEmpty
          ? const Center(child: Text('Tidak ada data'))
          : ListView.builder(
              itemCount: bookingsList.length,
              itemBuilder: (context, index) {
                final booking = bookingsList[index];
                final statusColor = _getStatusColor(booking.status);
                final carName = booking.car is Map ? booking.car['name'] : 'Mobil ID: ${booking.car}';

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(booking.bookingCode ?? 'No Code', style: const TextStyle(fontWeight: FontWeight.bold)),
                            Chip(
                              label: Text(
                                booking.status.toUpperCase(),
                                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: statusColor.withOpacity(0.1),
                            ),
                          ],
                        ),
                        Text('Mobil: $carName', style: const TextStyle(fontSize: 16)),
                        Text('Mulai: ${booking.startDate.toIso8601String().split('T')[0]}'),
                        Text('Selesai: ${booking.endDate.toIso8601String().split('T')[0]}'),
                        Text('Total: Rp ${booking.totalPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            if (booking.status == 'pending')
                              ElevatedButton(
                                onPressed: () => _updateStatus(booking, 'confirmed'),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                                child: const Text('Konfirmasi', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            if (booking.status == 'confirmed' || booking.status == 'active')
                              ElevatedButton(
                                onPressed: () => _updateStatus(booking, 'completed'),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                                child: const Text('Selesai', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            if (booking.status != 'cancelled' && booking.status != 'completed')
                              TextButton(
                                onPressed: () => _updateStatus(booking, 'cancelled'),
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                                child: const Text('Batalkan', style: TextStyle(fontSize: 12)),
                              ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
