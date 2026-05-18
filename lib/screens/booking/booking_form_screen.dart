import 'package:flutter/material.dart';
import 'package:tugaspaamodul6/models/car_model.dart';
import 'package:tugaspaamodul6/models/booking_model.dart';
import 'package:tugaspaamodul6/services/booking_service.dart';
import 'package:tugaspaamodul6/screens/payment/payment_screen.dart';
import 'package:tugaspaamodul6/widgets/loading_indicator.dart';

class BookingFormScreen extends StatefulWidget {
  final CarModel car;

  const BookingFormScreen({super.key, required this.car});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _startDate;
  DateTime? _endDate;
  final _pickupController = TextEditingController();
  final _returnController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;

  int get _duration {
    if (_startDate != null && _endDate != null) {
      final diff = _endDate!.difference(_startDate!).inDays;
      return diff == 0 ? 1 : diff; // Minimal 1 hari
    }
    return 0;
  }

  double get _totalPrice {
    return _duration * widget.car.pricePerDay;
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final initialDate = isStart
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? _startDate ?? DateTime.now().add(const Duration(days: 1)));
    
    final firstDate = isStart ? DateTime.now() : (_startDate ?? DateTime.now());
    
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          // Reset end date jika lebih kecil dari start date baru
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih tanggal mulai dan selesai.'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final booking = BookingModel(
        car: widget.car.id,
        startDate: _startDate!,
        endDate: _endDate!,
        totalPrice: _totalPrice,
        pickupLocation: _pickupController.text.trim(),
        returnLocation: _returnController.text.trim(),
        notes: _notesController.text.trim(),
      );

      final result = await BookingService.createBooking(booking);

      if (mounted) {
        // Pindah ke halaman pembayaran
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(booking: result),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _returnController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Pemesanan'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Memproses pesanan...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info Ringkas Mobil
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.directions_car, size: 40),
                      title: Text(widget.car.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Rp ${widget.car.pricePerDay.toStringAsFixed(0)} / hari'),
                    ),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text('Jadwal Sewa', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'Tanggal Mulai', border: OutlineInputBorder()),
                              child: Text(_startDate != null ? _startDate!.toIso8601String().split('T')[0] : 'Pilih'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'Tanggal Selesai', border: OutlineInputBorder()),
                              child: Text(_endDate != null ? _endDate!.toIso8601String().split('T')[0] : 'Pilih'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pickupController,
                      decoration: const InputDecoration(
                        labelText: 'Lokasi Pengambilan',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _returnController,
                      decoration: const InputDecoration(
                        labelText: 'Lokasi Pengembalian',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_off),
                      ),
                      validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Tambahan (Opsional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 32),
                    if (_startDate != null && _endDate != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Durasi Sewa:'),
                                Text('$_duration Hari', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Harga:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                Text(
                                  'Rp ${_totalPrice.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitBooking,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A1A2E),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Buat Pesanan', style: TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
