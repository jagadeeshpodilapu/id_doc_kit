import 'package:id_doc_kit/id_doc_kit.dart';
import 'material.dart';

class DemoDocument {
  const DemoDocument(
    this.type,
    this.title,
    this.category,
    this.capability,
    this.icon,
    this.sample,
  );
  final IdDocumentType type;
  final String title;
  final String category;
  final String capability;
  final IconData icon;
  final String sample;
  String get invalidSample => switch (type) {
    IdDocumentType.aadhaar => '1234',
    IdDocumentType.pan => 'ABC',
    IdDocumentType.gstin => '29ABC',
    IdDocumentType.drivingLicense => 'ZZ',
    IdDocumentType.voterId => 'ABC1',
    IdDocumentType.passport => 'A1',
    IdDocumentType.pinCode => '01234',
    IdDocumentType.email => 'not-an-email',
    IdDocumentType.phone => '1234',
  };
  static DemoDocument forType(IdDocumentType type) =>
      documents.firstWhere((d) => d.type == type);
}

// Fictional structural fixtures. They do not represent issued documents.
const documents = <DemoDocument>[
  DemoDocument(
    IdDocumentType.aadhaar,
    'Aadhaar',
    'Identity',
    '12-digit UID · checksum',
    Icons.fingerprint_rounded,
    '234567890124',
  ),
  DemoDocument(
    IdDocumentType.pan,
    'PAN',
    'Business & tax',
    'Format · holder category',
    Icons.badge_outlined,
    'ABCPD1234F',
  ),
  DemoDocument(
    IdDocumentType.gstin,
    'GSTIN',
    'Business & tax',
    'Structure · checksum · state',
    Icons.business_outlined,
    '29ABCPD1234F1Z8',
  ),
  DemoDocument(
    IdDocumentType.drivingLicense,
    'Driving license',
    'Identity',
    'State · year · legacy fallback',
    Icons.directions_car_outlined,
    'KA0120210001234',
  ),
  DemoDocument(
    IdDocumentType.voterId,
    'Voter ID',
    'Identity',
    'EPIC format · 2–3 letter prefix',
    Icons.how_to_vote_outlined,
    'ABC1234567',
  ),
  DemoDocument(
    IdDocumentType.passport,
    'Passport',
    'Identity',
    'Indian passport format',
    Icons.public_outlined,
    'A1234567',
  ),
  DemoDocument(
    IdDocumentType.pinCode,
    'PIN code',
    'Contact',
    '6-digit postal format',
    Icons.location_on_outlined,
    '500001',
  ),
  DemoDocument(
    IdDocumentType.email,
    'Email',
    'Contact',
    'Practical email syntax',
    Icons.alternate_email_rounded,
    'demo@example.test',
  ),
  DemoDocument(
    IdDocumentType.phone,
    'Phone',
    'Contact',
    'Indian mobile · +91 support',
    Icons.phone_outlined,
    '9876543210',
  ),
];
const telanganaGstin = '36ABCPD1234F1ZD';
const demoStates = <String, String>{
  '36': 'Telangana',
  '29': 'Karnataka',
  '27': 'Maharashtra',
  '33': 'Tamil Nadu',
  '07': 'Delhi',
  '37': 'Andhra Pradesh',
};
