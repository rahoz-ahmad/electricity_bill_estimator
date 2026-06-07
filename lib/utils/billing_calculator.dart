class BillingCalculator {
  /// Calculate total electricity charges based on tiered block pricing (in RM)
  static double calculateTotalCharges(double units) {
    double total = 0.0;

    if (units <= 0) return 0.0;

    // Block 1: First 200 kWh @ 21.8 sen/kWh
    if (units <= 200) {
      total = units * 0.218;
    }
    // Block 2: Next 100 kWh (201–300) @ 33.4 sen/kWh
    else if (units <= 300) {
      total = 200 * 0.218;
      total += (units - 200) * 0.334;
    }
    // Block 3: Next 300 kWh (301–600) @ 51.6 sen/kWh
    else if (units <= 600) {
      total = 200 * 0.218;
      total += 100 * 0.334;
      total += (units - 300) * 0.516;
    }
    // Block 4: Next 300 kWh (601–1000) @ 54.6 sen/kWh
    else {
      total = 200 * 0.218;
      total += 100 * 0.334;
      total += 300 * 0.516;
      total += (units - 600) * 0.546;
    }

    return double.parse(total.toStringAsFixed(3));
  }

  /// Calculate final cost after applying rebate percentage
  static double calculateFinalCost(double totalCharges, double rebatePercent) {
    double rebateAmount = totalCharges * (rebatePercent / 100);
    double final_ = totalCharges - rebateAmount;
    return double.parse(final_.toStringAsFixed(2));
  }

  /// Returns a breakdown string for display
  static String getChargesBreakdown(double units) {
    if (units <= 0) return '';
    StringBuffer sb = StringBuffer();

    if (units <= 200) {
      sb.writeln('Block 1: ${units.toStringAsFixed(0)} kWh × RM0.218');
    } else if (units <= 300) {
      sb.writeln(
        'Block 1: 200 kWh × RM0.218 = RM${(200 * 0.218).toStringAsFixed(2)}',
      );
      sb.writeln(
        'Block 2: ${(units - 200).toStringAsFixed(0)} kWh × RM0.334 = RM${((units - 200) * 0.334).toStringAsFixed(2)}',
      );
    } else if (units <= 600) {
      sb.writeln(
        'Block 1: 200 kWh × RM0.218 = RM${(200 * 0.218).toStringAsFixed(2)}',
      );
      sb.writeln(
        'Block 2: 100 kWh × RM0.334 = RM${(100 * 0.334).toStringAsFixed(2)}',
      );
      sb.writeln(
        'Block 3: ${(units - 300).toStringAsFixed(0)} kWh × RM0.516 = RM${((units - 300) * 0.516).toStringAsFixed(3)}',
      );
    } else {
      sb.writeln(
        'Block 1: 200 kWh × RM0.218 = RM${(200 * 0.218).toStringAsFixed(2)}',
      );
      sb.writeln(
        'Block 2: 100 kWh × RM0.334 = RM${(100 * 0.334).toStringAsFixed(2)}',
      );
      sb.writeln(
        'Block 3: 300 kWh × RM0.516 = RM${(300 * 0.516).toStringAsFixed(2)}',
      );
      sb.writeln(
        'Block 4: ${(units - 600).toStringAsFixed(0)} kWh × RM0.546 = RM${((units - 600) * 0.546).toStringAsFixed(3)}',
      );
    }
    return sb.toString().trim();
  }
}
