import 'package:flutter/material.dart';
import 'package:tugaspaamodul6/models/booking_model.dart';
import 'package:tugaspaamodul6/models/payment_model.dart';
import 'package:tugaspaamodul6/services/payment_service.dart';
import 'package:tugaspaamodul6/screens/booking/my_bookings_screen.dart';
import 'package:tugaspaamodul6/widgets/loading_indicator.dart';

class PaymentDetailScreen extends StatefulWidget {
  final BookingModel booking;
  final String selectedMethod;
  final String? selectedSubMethod;

  const PaymentDetailScreen({
    super.key,
    required this.booking,
    required this.selectedMethod,
    this.selectedSubMethod,
  });

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _transactionIdController = TextEditingController();
  final _notesController = TextEditingController();

  String get _methodName {
    switch (widget.selectedMethod) {
      case 'transfer_bank': return 'Transfer Bank${widget.selectedSubMethod != null ? ' (${widget.selectedSubMethod})' : ''}';
      case 'kartu_kredit': return 'Kartu Kredit';
      case 'e_wallet': return 'E-Wallet${widget.selectedSubMethod != null ? ' (${widget.selectedSubMethod})' : ''}';
      default: return 'Pembayaran';
    }
  }

  Future<void> _processPayment() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final payment = PaymentModel(
        booking: widget.booking.id,
        amount: widget.booking.totalPrice,
        method: widget.selectedMethod,
        bankName: widget.selectedSubMethod, // Gunakan subMethod (BCA/OVO) sebagai bankName
        accountNumber: _accountNumberController.text.trim(),
        accountName: _accountNameController.text.trim(),
        transactionId: _transactionIdController.text.trim(),
        notes: _notesController.text.trim(),
      );

      await PaymentService.createPayment(payment);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembayaran berhasil dicatat!'), backgroundColor: Colors.green),
        );
        // Kembali ke halaman root/home, lalu push riwayat pesanan agar stack navigasi bersih
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
          (route) => route.isFirst,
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
    _accountNumberController.dispose();
    _accountNameController.dispose();
    _transactionIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail $_methodName'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Memproses pembayaran...')
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Column(
                      children: [
                        const Text('Total Tagihan', style: TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),
                        Text(
                          'Rp ${widget.booking.totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Silakan lengkapi data berikut:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _accountNumberController,
                              decoration: InputDecoration(
                                labelText: widget.selectedMethod == 'transfer_bank' ? 'No. Rekening' : 'No. Kartu / No. HP',
                                border: const OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (val) => val == null || val.isEmpty ? 'Wajib diisi' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _accountNameController,
                              decoration: const InputDecoration(labelText: 'Nama Pemilik Rekening / Akun', border: OutlineInputBorder()),
                              validator: (val) => val == null || val.isEmpty ? 'Wajib diisi' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _transactionIdController,
                              decoration: const InputDecoration(labelText: 'ID Transaksi (Opsional)', border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _notesController,
                              decoration: const InputDecoration(labelText: 'Catatan (Opsional)', border: OutlineInputBorder()),
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _processPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A1A2E),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Konfirmasi Pembayaran', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  )
                ],
              ),
            ),
    );
  }
}
