import 'package:equatable/equatable.dart';

/// What a school chose to print at the head of its fee receipts, under its name (PRD 8.4).
class FeeReceiptChoice extends Equatable {
  const new({
    required this.showLogo,
    required this.showAddress,
    required this.showPhone,
    this.address,
    this.phone,
  });

  final bool showLogo;
  final bool showAddress;

  /// Printed instead of the school profile's address; null follows the profile.
  final String? address;
  final bool showPhone;

  /// Printed instead of the school profile's phone number; null follows the profile.
  final String? phone;

  @override
  List<Object?> get props => [showLogo, showAddress, address, showPhone, phone];
}

/// What the school's profile holds that a receipt can print.
class FeeReceiptProfile extends Equatable {
  const new({this.address, this.phone, this.logoUrl, this.logoPrintable = false});

  final String? address;
  final String? phone;
  final String? logoUrl;

  /// False when the logo is a picture a receipt cannot draw (a WebP one, say).
  final bool logoPrintable;

  @override
  List<Object?> get props => [address, phone, logoUrl, logoPrintable];
}

/// The choice in force for an Institution (FEE-16), and what its profile holds to choose from.
class FeeReceiptSettings extends Equatable {
  const new({required this.version, required this.choice, required this.profile});

  /// 0 while the Institution has saved none.
  final int version;
  final FeeReceiptChoice choice;
  final FeeReceiptProfile profile;

  @override
  List<Object?> get props => [version, choice, profile];
}
