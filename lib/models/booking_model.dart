class BookingModel {
  final String? id;
  final String? bookingCode;
  final dynamic user; // Bisa String ID atau Map data user
  final dynamic car; // Bisa String ID atau Map data mobil
  final DateTime startDate;
  final DateTime endDate;
  final int? duration;
  final double totalPrice;
  final String status;
  final String pickupLocation;
  final String returnLocation;
  final String? notes;
  final String paymentStatus;

  BookingModel({
    this.id,
    this.bookingCode,
    this.user,
    this.car,
    required this.startDate,
    required this.endDate,
    this.duration,
    required this.totalPrice,
    this.status = 'pending',
    required this.pickupLocation,
    required this.returnLocation,
    this.notes,
    this.paymentStatus = 'unpaid',
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['_id'] ?? json['id'],
      bookingCode: json['bookingCode'],
      user: json['user'],
      car: json['car'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      duration: json['duration'],
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      pickupLocation: json['pickupLocation'] ?? '',
      returnLocation: json['returnLocation'] ?? '',
      notes: json['notes'],
      paymentStatus: json['paymentStatus'] ?? 'unpaid',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (car is String) 'car': car,
      'startDate': startDate.toIso8601String().split('T')[0],
      'endDate': endDate.toIso8601String().split('T')[0],
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
      if (notes != null) 'notes': notes,
    };
  }
}
