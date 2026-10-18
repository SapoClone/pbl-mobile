import 'package:json_annotation/json_annotation.dart';

part 'register_body.g.dart';

@JsonSerializable(checked: true, createFactory: false)
class RegisterBody {
  const RegisterBody({
    required this.email,
    required this.password,
    required this.name,
  });

  final String email;
  final String password;
  final String name;

  Map<String, dynamic> toJson() => _$RegisterBodyToJson(this);
}
