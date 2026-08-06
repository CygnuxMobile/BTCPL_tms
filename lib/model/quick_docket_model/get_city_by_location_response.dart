import 'dart:convert';

GetCityByLocationResponse getCityByLocationResponseFromJson(String str) =>
    GetCityByLocationResponse.fromJson(json.decode(str));

class GetCityByLocationResponse {
  final int statusCode;
  final int status;
  final CityByLocData data;
  final String message;

  GetCityByLocationResponse({
    required this.statusCode,
    required this.status,
    required this.data,
    required this.message,
  });

  factory GetCityByLocationResponse.fromJson(Map<String, dynamic> json) =>
      GetCityByLocationResponse(
        statusCode: json["statusCode"] ?? 0,
        status: json["status"] ?? 0,
        data: CityByLocData.fromJson(json["data"] ?? {}),
        message: json["message"] ?? "",
      );
}

class CityByLocData {
  final String location;
  final List<LocationCode> locationCodes;

  CityByLocData({
    required this.location,
    required this.locationCodes,
  });

  factory CityByLocData.fromJson(Map<String, dynamic> json) => CityByLocData(
        location: json["location"] ?? "",
        locationCodes: json["locationCodes"] == null
            ? []
            : List<LocationCode>.from(
                json["locationCodes"].map((x) => LocationCode.fromJson(x))),
      );
}

class LocationCode {
  final String location;

  LocationCode({
    required this.location,
  });

  factory LocationCode.fromJson(Map<String, dynamic> json) => LocationCode(
        location: json["location"] ?? "",
      );
}
