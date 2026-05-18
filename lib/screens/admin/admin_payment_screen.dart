import 'package:flutter/material.dart';
import 'package:tugaspaamodul6/models/payment_model.dart';
import 'package:tugaspaamodul6/services/payment_service.dart';
import 'package:tugaspaamodul6/widgets/loading_indicator.dart';

class AdminPaymentScreen extends StatefulWidget {
  final bool isNested;
  const AdminPaymentScreen({super.key, this.isNested = false});

  @override
  State<AdminPaymentScreen> createState() => _AdminPaymentScreenState();
}

class _AdminPaymentScreenState extends State<AdminPaymentScreen> {
  List<PaymentModel> _payments = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final payments = await PaymentService.getAllPayments();
      if (mounted) {
        setState(() {
          _payments = payments;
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

  Future<void> _updateStatus(PaymentModel payment, String newStatus) async {
    try {
      await PaymentService.updatePaymentStatus(payment.id!, newStatus);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pembayaran $newStatus'), backgroundColor: Colors.green),
      );
      _fetchPayments(); // Refresh data
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'success': return Colors.green;
      case 'failed': return Colors.red;
      case 'refunded': return Colors.grey;
      default: return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter payments
    final pendingPayments = _payments.where((p) => p.status == 'pending').toList();
    final verifiedPayments = _payments.where((p) => p.status != 'pending').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Verifikasi Pembayaran'),
          backgroundColor: const Color(0xFF1A1A2E),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.blue,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Belum Terverifikasi'),
              Tab(text: 'Sudah Terverifikasi'),
            ],
          ),
        ),
        body: _isLoading
            ? const LoadingIndicator(message: 'Memuat data pembayaran...')
            : _errorMessage.isNotEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_errorMessage, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _fetchPayments, child: const Text('Coba Lagi')),
                      ],
                    ),
                  )
                : TabBarView(
                    children: [
                      _buildPaymentList(pendingPayments),
                      _buildPaymentList(verifiedPayments),
                    ],
                  ),
      ),
    );
  }

  Widget _buildPaymentList(List<PaymentModel> paymentsList) {
    return RefreshIndicator(
      onRefresh: _fetchPayments,
      child: paymentsList.isEmpty
          ? const Center(child: Text('Tidak ada data'))
          : ListView.builder(
              itemCount: paymentsList.length,
              itemBuilder: (context, index) {
                final payment = paymentsList[index];
                final statusColor = _getStatusColor(payment.status);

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
                            Text(
                              payment.paymentCode ?? 'No Code',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Chip(
                              label: Text(
                                payment.status.toUpperCase(),
                                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: statusColor.withOpacity(0.1),
                            ),
                          ],
                        ),
                        Text('Metode: ${payment.method.toUpperCase()}'),
                        Text(
                          'Jumlah: Rp ${payment.amount.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        if (payment.proofOfPayment != null)
                          InkWell(
                            onTap: () {},
                            child: const Text('Lihat Bukti Pembayaran', style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline)),
                          ),
                        const Divider(),
                        if (payment.status == 'pending')
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton(
                                onPressed: () => _updateStatus(payment, 'success'),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                child: const Text('Verifikasi (Success)', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                              TextButton(
                                onPressed: () => _updateStatus(payment, 'failed'),
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                                child: const Text('Tolak (Failed)', style: TextStyle(fontSize: 12)),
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
