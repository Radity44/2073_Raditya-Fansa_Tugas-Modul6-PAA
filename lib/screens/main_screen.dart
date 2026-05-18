import 'package:flutter/material.dart';
import 'package:tugaspaamodul6/screens/car/car_list_screen.dart';
import 'package:tugaspaamodul6/screens/booking/my_bookings_screen.dart';
import 'package:tugaspaamodul6/screens/admin/admin_booking_screen.dart';
import 'package:tugaspaamodul6/screens/admin/admin_payment_screen.dart';
import 'package:tugaspaamodul6/screens/admin/admin_user_screen.dart';

class MainScreen extends StatefulWidget {
  final String role;

  const MainScreen({super.key, required this.role});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _userPages;
  late final List<Widget> _adminPages;

  @override
  void initState() {
    super.initState();
    _userPages = [
      const CarListScreen(isNested: true),
      const MyBookingsScreen(isNested: true),
    ];
    _adminPages = [
      const CarListScreen(isNested: true),
      const AdminBookingScreen(isNested: true),
      const AdminPaymentScreen(isNested: true),
      const AdminUserScreen(isNested: true),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.role == 'admin';
    final pages = isAdmin ? _adminPages : _userPages;

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        backgroundColor: const Color(0xFF1A1A2E),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: isAdmin
            ? const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.car_rental),
                  label: 'Mobil',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.book_online),
                  label: 'Pemesanan',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.payments),
                  label: 'Pembayaran',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.people),
                  label: 'Pengguna',
                ),
              ]
            : const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.car_rental),
                  label: 'Sewa Mobil',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long),
                  label: 'Pesanan Saya',
                ),
              ],
      ),
    );
  }
}
