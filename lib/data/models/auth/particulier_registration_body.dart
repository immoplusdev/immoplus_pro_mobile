import 'package:freezed_annotation/freezed_annotation.dart';

part 'particulier_registration_body.freezed.dart';
part 'particulier_registration_body.g.dart';

@freezed
class ParticulierRegistrationBody with _$ParticulierRegistrationBody {
  factory ParticulierRegistrationBody(
      {String? avatar,
      String? firstName,
      String? lastName,
      //@JsonKey(name: 'city') String? city,
      String? email,
      String? phoneNumber,
      String? password,
      String? activite,
      String? photoIdentiteId,
      String? pieceIdentiteId,
      String? pieceIdentiteVersoId,
      String? token,
      String? provider,
      @JsonKey(includeIfNull: false) String? referralCode}) = _ParticulierRegistrationBody;

  factory ParticulierRegistrationBody.fromJson(Map<String, dynamic> json) =>
      _$ParticulierRegistrationBodyFromJson(json);
}
