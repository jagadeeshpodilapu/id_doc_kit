class GstinUtils {
  static const String _chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  /// Validates GSTIN checksum using Luhn Mod 36 algorithm.
  static bool validateChecksum(String gstin) {
    if (gstin.length != 15) return false;

    int sum = 0;
    for (int i = 0; i < 14; i++) {
      int val = _chars.indexOf(gstin[i]);
      if (val == -1) return false;

      // Weight is 1 for odd positions, 2 for even (1-based index)
      // i=0 (Pos 1) -> weight 1
      // i=1 (Pos 2) -> weight 2
      int weight = (i % 2 == 0) ? 1 : 2;
      int product = val * weight;

      // sum += (prod / 36) + (prod % 36)
      sum += (product ~/ 36) + (product % 36);
    }

    int checkSumDigitValue = (36 - (sum % 36)) % 36;
    return gstin[14] == _chars[checkSumDigitValue];
  }
}
