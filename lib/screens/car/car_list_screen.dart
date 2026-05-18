import 'package:flutter/material.dart';
import 'dart:async';

import 'package:tugaspaamodul6/models/car_model.dart';
import 'package:tugaspaamodul6/services/car_service.dart';
import 'package:tugaspaamodul6/widgets/car_card.dart';
import 'package:tugaspaamodul6/widgets/loading_indicator.dart';
import 'package:tugaspaamodul6/screens/car/car_form_screen.dart';
import 'package:tugaspaamodul6/services/auth_service.dart';
import 'package:tugaspaamodul6/screens/login_screen.dart';
import 'package:tugaspaamodul6/screens/car/car_detail_screen.dart';


class CarListScreen extends StatefulWidget {
  final bool isNested;
  const CarListScreen({super.key, this.isNested = false});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  List<CarModel> _cars = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _role = 'user';
  String _userName = 'User';

  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadRole();
    _fetchCars();
  }

  Future<void> _loadRole() async {
    final role = await AuthService.getRole();
    final name = await AuthService.getName();

    if (mounted) {
      setState(() {
        _role = role ?? 'user';
        _userName = name ?? 'User';
      });
    }
  }

  Future<void> _fetchCars([String? searchQuery]) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final result = await CarService.getCars(search: searchQuery);

      if (mounted) {
        setState(() {
          _cars = result['cars'] as List<CarModel>;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteCar(CarModel car) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Mobil'),
        content: Text('Apakah Anda yakin ingin menghapus ${car.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await CarService.deleteCar(car.id!);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mobil berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );

          _fetchCars();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                e.toString().replaceAll('Exception: ', ''),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
          (route) => false,
        );
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Car Rental ${_role.toUpperCase()}'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting Text
                Text(
                  _role == 'admin' ? 'Halo admin,' : 'Halo $_userName,',
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Selamat datang kembali 👋',
                  style: TextStyle(color: Colors.black87, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                // Search Bar
                TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Cari mobil',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                          });
                          _fetchCars();
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {});

                if (_debounce?.isActive ?? false) {
                  _debounce!.cancel();
                }

                _debounce = Timer(
                  const Duration(milliseconds: 500),
                  () {
                    _fetchCars(value);
                  },
                );
              },
            ),
          ],
        ),
      ),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator(
                    message: 'Memuat data mobil...',
                  )
                : _errorMessage.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _errorMessage,
                              style: const TextStyle(
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                _fetchCars(_searchController.text);
                              },
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    : _cars.isEmpty
                        ? const Center(
                            child: Text('Tidak ada data mobil'),
                          )
                        : RefreshIndicator(
                            onRefresh: () {
                              return _fetchCars(_searchController.text);
                            },
                            child: ListView.builder(
                              itemCount: _cars.length,
                              itemBuilder: (context, index) {
                                final car = _cars[index];

                                return CarCard(
                                  car: car,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => CarDetailScreen(car: car, role: _role),
                                      ),
                                    );
                                  },
                                  onEdit: _role == 'admin'
                                      ? () async {
                                          final result =
                                              await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  CarFormScreen(car: car),
                                            ),
                                          );

                                          if (result == true) {
                                            _fetchCars(_searchController.text);
                                          }
                                        }
                                      : null,
                                  onDelete: _role == 'admin'
                                      ? () => _deleteCar(car)
                                      : null,
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: _role == 'admin'
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF1A1A2E),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CarFormScreen(),
                  ),
                );

                if (result == true) {
                  _fetchCars(_searchController.text);
                }
              },
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            )
          : null,
    );
  }
}