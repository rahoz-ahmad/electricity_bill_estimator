class BillRecord {
  int? id;
  String month;
  double unitUsed;
  double totalCharges;
  double rebatePercentage;
  double finalCost;

  BillRecord({
    this.id,
    required this.month,
    required this.unitUsed,
    required this.totalCharges,
    required this.rebatePercentage,
    required this.finalCost,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'month': month,
      'unitUsed': unitUsed,
      'totalCharges': totalCharges,
      'rebatePercentage': rebatePercentage,
      'finalCost': finalCost,
    };
  }

  factory BillRecord.fromMap(Map<String, dynamic> map) {
    return BillRecord(
      id: map['id'],
      month: map['month'],
      unitUsed: map['unitUsed'],
      totalCharges: map['totalCharges'],
      rebatePercentage: map['rebatePercentage'],
      finalCost: map['finalCost'],
    );
  }
}
