import 'package:dio/dio.dart';
import 'package:nexed/core/network/api_constants.dart';
import 'package:nexed/core/network/dio_client.dart';

enum UserRole {
  student,
  doctor,
  admin;

  String get label => name[0].toUpperCase() + name.substring(1);
}

class SignUpRequest {
  SignUpRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.nationalId,
    required this.phoneNumber,
    required this.role,
    this.birthDay,
    this.birthMonth,
    this.birthYear,
    this.address,
    this.gender,
    this.profileImage,
  });

  final String name;
  final String email;
  final String password;
  final String nationalId;
  final String phoneNumber;
  final UserRole role;
  final int? birthDay;
  final int? birthMonth;
  final int? birthYear;
  final String? address;
  final String? gender;
  final String? profileImage;


  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'national_id': nationalId.trim(),
      'phonenumber': phoneNumber,
      'role': role.name,
      'birth_day': birthDay,
      'birth_month': birthMonth,
      'birth_year': birthYear,
      'address': address?.trim(),
      'gender': gender,
      'profil_image': profileImage,
    };
    map.removeWhere((_, v) => v == null || (v is String && v.isEmpty));
    return map;
  }
}

class SignUpService {
  SignUpService({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  Future<String> signUp(SignUpRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.register,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map && data['message'] is String) {
        return data['message'] as String;
      }
      return 'Account created successfully.';
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
