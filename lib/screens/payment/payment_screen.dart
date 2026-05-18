import 'package:flutter/material.dart';
import 'package:tugaspaamodul6/models/booking_model.dart';
import 'package:tugaspaamodul6/screens/payment/payment_detail_screen.dart';

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;

  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'transfer_bank';
  String _selectedSubMethod = 'BCA';

  final List<String> _bankOptions = ['BCA', 'Mandiri', 'BNI', 'BRI', 'Danamon', 'BSI'];
  final List<String> _ewalletOptions = ['OVO', 'GoPay', 'Dana', 'ShopeePay'];

  final List<Map<String, dynamic>> _paymentMethods = [
    {'id': 'transfer_bank', 'name': 'Transfer Bank', 'icon': Icons.account_balance, 'hasSub': true},
    {'id': 'kartu_kredit', 'name': 'Kartu Kredit', 'icon': Icons.credit_card, 'hasSub': false},
    {'id': 'e_wallet', 'name': 'E-Wallet', 'icon': Icons.account_balance_wallet, 'hasSub': true},
  ];

  void _proceedToDetail() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentDetailScreen(
          booking: widget.booking,
          selectedMethod: _selectedMethod,
          selectedSubMethod: _paymentMethods.firstWhere((m) => m['id'] == _selectedMethod)['hasSub'] ? _selectedSubMethod : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total Tagihan', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text(
              'Rp ${widget.booking.totalPrice.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 32),
            const Text('Pilih Metode Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _paymentMethods.length,
                itemBuilder: (context, index) {
                  final method = _paymentMethods[index];
                  final isSelected = _selectedMethod == method['id'];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      side: BorderSide(
                        color: isSelected ? Colors.blue : Colors.transparent,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(method['icon'], color: isSelected ? Colors.blue : Colors.grey),
                          title: Text(method['name'], style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle, color: Colors.blue)
                              : null,
                          onTap: () {
                            setState(() {
                              _selectedMethod = method['id'];
                              // Reset sub method ke default tiap kategori
                              if (_selectedMethod == 'transfer_bank') _selectedSubMethod = _bankOptions.first;
                              if (_selectedMethod == 'e_wallet') _selectedSubMethod = _ewalletOptions.first;
                            });
                          },
                        ),
                        if (isSelected && method['hasSub'])
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: (_selectedMethod == 'transfer_bank' ? _bankOptions : _ewalletOptions).map((sub) {
                                final isSubSelected = _selectedSubMethod == sub;
                                return ChoiceChip(
                                  label: Text(sub),
                                  selected: isSubSelected,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _selectedSubMethod = sub);
                                    }
                                  },
                                  selectedColor: Colors.blue.shade100,
                                  labelStyle: TextStyle(
                                    color: isSubSelected ? Colors.blue.shade900 : Colors.black,
                                    fontWeight: isSubSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _proceedToDetail,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A1A2E),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Lanjut', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
