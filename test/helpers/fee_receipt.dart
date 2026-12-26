import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';

const receiptProfile = FeeReceiptProfile(
  address: '12 Temple Road, Jayanagar, Bengaluru 560041',
  phone: '+91 90000 00000',
  logoUrl: 'https://files.example.com/public/logo.png',
  logoPrintable: true,
);

/// Logo and address on, following the profile; the phone number off.
const receiptSettings = FeeReceiptSettings(
  version: 2,
  choice: FeeReceiptChoice(showLogo: true, showAddress: true, showPhone: false),
  profile: receiptProfile,
);

/// What FEE-16 answers for [receiptSettings].
Map<String, Object?> receiptSettingsJson({
  int version = 2,
  String? address,
  String? phone,
  bool showPhone = false,
}) => {
  'version': version,
  'showLogo': true,
  'showAddress': true,
  'address': address,
  'showPhone': showPhone,
  'phone': phone,
  'profile': {
    'address': receiptProfile.address,
    'phone': receiptProfile.phone,
    'logoUrl': receiptProfile.logoUrl,
    'logoPrintable': true,
  },
};
