class Patient {
  const Patient({
    required this.id,
    required this.name,
    this.relation,
    this.dob,
    this.gender,
    this.phone,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      relation: json['relation'] as String?,
      dob: json['dob'] as String?,
      gender: json['gender'] as String?,
      phone: json['phone'] as String?,
    );
  }

  final int id;
  final String name;
  final String? relation;
  final String? dob;
  final String? gender;
  final String? phone;

  bool get isSelf => relation == 'self';
}
