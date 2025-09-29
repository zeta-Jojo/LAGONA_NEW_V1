enum DocumentType {
  dti('DTI Certificate', 'dti'),
  businessPermit('Mayor\'s Business Permit', 'business_permit'),
  dohSanitary('DOH Sanitary Permit', 'doh'),
  birRegistration('BIR Registration', 'bir'),
  businessLogo('Business Logo', 'logo'),
  gcashQr('GCash QR Code', 'gcash_qr');

  const DocumentType(this.displayName, this.dbValue);

  final String displayName;
  final String dbValue;

  static DocumentType fromDbValue(String value) {
    return DocumentType.values.firstWhere(
      (type) => type.dbValue == value,
      orElse: () => DocumentType.dti,
    );
  }

  String get description {
    switch (this) {
      case DocumentType.dti:
        return 'Department of Trade and Industry registration certificate';
      case DocumentType.businessPermit:
        return 'Municipal business permit from local government';
      case DocumentType.dohSanitary:
        return 'Department of Health sanitary permit for food establishments';
      case DocumentType.birRegistration:
        return 'Bureau of Internal Revenue registration certificate';
      case DocumentType.businessLogo:
        return 'Restaurant logo for branding and display';
      case DocumentType.gcashQr:
        return 'GCash QR code for payment processing';
    }
  }

  bool get isRequired {
    switch (this) {
      case DocumentType.dti:
      case DocumentType.businessPermit:
      case DocumentType.dohSanitary:
      case DocumentType.birRegistration:
        return true;
      case DocumentType.businessLogo:
      case DocumentType.gcashQr:
        return false;
    }
  }
}