enum ItemStatus {
  available('Available'),
  outOfStock('Out of Stock'),
  discontinued('Discontinued');

  const ItemStatus(this.displayName);

  final String displayName;

  /// Convert from database string value
  static ItemStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'available':
        return ItemStatus.available;
      case 'outofstock':
      case 'out_of_stock':
        return ItemStatus.outOfStock;
      case 'discontinued':
        return ItemStatus.discontinued;
      default:
        return ItemStatus.available;
    }
  }

  /// Convert to database string value
  String toDbString() {
    switch (this) {
      case ItemStatus.available:
        return 'available';
      case ItemStatus.outOfStock:
        return 'outOfStock';
      case ItemStatus.discontinued:
        return 'discontinued';
    }
  }
}