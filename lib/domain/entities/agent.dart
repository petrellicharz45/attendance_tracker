class Agent {
  final int id;
  final String name;
  final String shop;
  final String region;
  final String status;
  final String tl;
  final String phone;
  final String country;
  final bool biometricEnrolled;

  Agent({
    required this.id,
    required this.name,
    required this.shop,
    required this.region,
    required this.status,
    required this.tl,
    required this.phone,
    required this.country,
    this.biometricEnrolled = false,
  });

  Agent copyWith({
    String? name,
    String? shop,
    String? region,
    String? status,
    String? tl,
    String? phone,
    String? country,
    bool? biometricEnrolled,
  }) {
    return Agent(
      id: id,
      name: name ?? this.name,
      shop: shop ?? this.shop,
      region: region ?? this.region,
      status: status ?? this.status,
      tl: tl ?? this.tl,
      phone: phone ?? this.phone,
      country: country ?? this.country,
      biometricEnrolled: biometricEnrolled ?? this.biometricEnrolled,
    );
  }
}
