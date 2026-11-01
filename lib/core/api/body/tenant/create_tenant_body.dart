class CreateTenantBody {
  const CreateTenantBody({
    required this.name,
    required this.subdomain,
    this.phone,
    this.email,
    this.address,
  });

  final String name;
  final String subdomain;
  final String? phone;
  final String? email;
  final String? address;

  Map<String, dynamic> toJson() => {
    'name': name,
    'subdomain': subdomain,
    if (phone != null && phone!.isNotEmpty) 'phone': phone,
    if (email != null && email!.isNotEmpty) 'email': email,
    if (address != null && address!.isNotEmpty) 'address': address,
  };
}
