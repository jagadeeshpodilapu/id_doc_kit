/// Identifier categories supported by explicit validation.
enum IdDocumentType {
  /// A 12-digit Aadhaar number (VID is not supported).
  aadhaar,

  /// A ten-character PAN.
  pan,

  /// A driving license, including permissive legacy/fallback formats.
  drivingLicense,

  /// A 15-character GSTIN.
  gstin,

  /// A voter EPIC with two or three letters and seven digits.
  voterId,

  /// An Indian passport number.
  passport,

  /// A six-digit Indian postal PIN.
  pinCode,

  /// An email address under the package's practical syntax rules.
  email,

  /// An Indian mobile number with optional country/trunk prefix.
  phone,
}
