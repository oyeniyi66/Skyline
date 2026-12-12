/// A geographic place returned by Open-Meteo geocoding, or restored from storage.
class Place {
  const Place({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.admin1,
    this.countryCode,
  });

  final String name;
  final String country;
  final String? admin1; // state / region
  final String? countryCode;
  final double latitude;
  final double longitude;

  /// "Ilorin, Nigeria"
  String get label => '$name, $country';

  factory Place.fromGeocoding(Map<String, dynamic> json) {
    return Place(
      name: (json['name'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      admin1: json['admin1']?.toString(),
      countryCode: json['country_code']?.toString(),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'country': country,
        'admin1': admin1,
        'country_code': countryCode,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory Place.fromJson(Map<String, dynamic> json) => Place(
        name: json['name'] as String,
        country: json['country'] as String,
        admin1: json['admin1'] as String?,
        countryCode: json['country_code'] as String?,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
      );

  /// Two places are "the same" if their coordinates match closely.
  @override
  bool operator ==(Object other) =>
      other is Place &&
      other.name == name &&
      other.country == country &&
      (other.latitude - latitude).abs() < 0.01 &&
      (other.longitude - longitude).abs() < 0.01;

  @override
  int get hashCode => Object.hash(name, country, latitude.toStringAsFixed(2),
      longitude.toStringAsFixed(2));
}
