class PaymentModel {
  final String? id;
  final String? paymentCode;
  final dynamic booking;
  final dynamic user;
  final double amount;
  final String method;
  final String status;
  final String? proofOfPayment;
  final String? bankName;
  final String? accountNumber;
  final String? accountName;
  final String? transactionId;
  final String? notes;
  final DateTime? paidAt;

  PaymentModel({
    this.id,
    this.paymentCode,
    this.booking,
    this.user,
    required this.amount,
    required this.method,
    this.status = 'pending',
    this.proofOfPayment,
    this.bankName,
    this.accountNumber,
    this.accountName,
    this.transactionId,
    this.notes,
    this.paidAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['_id'] ?? json['id'],
      paymentCode: json['paymentCode'],
      booking: json['booking'],
      user: json['user'],
      amount: (json['amount'] ?? 0).toDouble(),
      method: json['method'] ?? 'transfer_bank',
      status: json['status'] ?? 'pending',
      proofOfPayment: json['proofOfPayment'],
      bankName: json['bankName'],
      accountNumber: json['accountNumber'],
      accountName: json['accountName'],
      transactionId: json['transactionId'],
      notes: json['notes'],
      paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': booking is Map ? (booking['_id'] ?? booking['id']) : booking,
      'amount': amount,
      'method': method,
      if (bankName != null && bankName!.isNotEmpty) 'bankName': bankName,
      if (accountNumber != null && accountNumber!.isNotEmpty) 'accountNumber': accountNumber,
      if (accountName != null && accountName!.isNotEmpty) 'accountName': accountName,
      if (transactionId != null && transactionId!.isNotEmpty) 'transactionId': transactionId,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      if (proofOfPayment != null) 'proofOfPayment': proofOfPayment,
    };
  }
}
