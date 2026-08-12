/// Mirrors models/country.ts, division.model.ts, district.model.ts,
/// policeStation.model.ts.
///
/// The Angular versions used nested `{ id }` refs for parent FKs when
/// *saving*; for the read-only cascading dropdowns we only need `id` + `name`
/// so a single lightweight model covers Country/Division/District/PoliceStation
/// list responses.

class AddressItem {
  AddressItem({
    required this.id,
    required this.name,
    this.nameBn,
  });

  final int id;
  final String name;
  final String? nameBn;

  factory AddressItem.fromJson(Map<String, dynamic> json) => AddressItem(
    id: json['id'] as int,
    name: (json['name'] ?? '') as String,
    nameBn: json['nameBn'] as String?,
  );
}
