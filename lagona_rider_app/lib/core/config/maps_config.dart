class MapsConfig {
  static const String googleMapsApiKey = 'AIzaSyCxDy_j6d_ihjneRAXhWvASUGcnt7tfSDw';
  
  // Default center coordinates for Cebu City, Philippines
  static const double defaultLatitude = 10.3157;
  static const double defaultLongitude = 123.8854;
  
  // Map styling and configuration
  static const double defaultZoom = 13.0;
  static const double orderPinZoom = 14.0;
  static const double maxZoom = 20.0;
  static const double minZoom = 10.0;
  
  // Map style for better visibility (optional)
  static const String mapStyle = '''[
    {
      "featureType": "poi.business",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "poi.park",
      "elementType": "labels.text",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "transit",
      "elementType": "labels.icon",
      "stylers": [{"visibility": "off"}]
    }
  ]''';
  
  // Cebu City bounds for order clustering
  static const double cebuNorthBound = 10.4500;
  static const double cebuSouthBound = 10.2000;
  static const double cebuEastBound = 123.9500;
  static const double cebuWestBound = 123.8000;
  
  // Helper method to check if coordinates are within Cebu City
  static bool isWithinCebuBounds(double latitude, double longitude) {
    return latitude >= cebuSouthBound &&
           latitude <= cebuNorthBound &&
           longitude >= cebuWestBound &&
           longitude <= cebuEastBound;
  }
}