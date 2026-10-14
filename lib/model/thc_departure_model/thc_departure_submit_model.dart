import 'dart:convert';

String thcDepartureSubmitRequestToJson(ThcDepartureSubmitRequest data) =>
    json.encode(data.toJson());

class ThcDepartureSubmitRequest {
  ThcDepartureSubmitRequest({
    required this.thcno,
    required this.atd,
    required this.deptimeFlight,
    required this.sealnoIn,
    required this.outRemarks,
    required this.baseUserName,
    required this.baseLocationCode,
  });

  final String thcno;
  final String atd;
  final String deptimeFlight;
  final String sealnoIn;
  final String outRemarks;
  final String baseUserName;
  final String baseLocationCode;

  Map<String, dynamic> toJson() => {
        "thcno": thcno,
        "atd": atd,
        "deptime_flight": deptimeFlight,
        "sealno_in": sealnoIn,
        "outRemarks": outRemarks,
        "baseUserName": baseUserName,
        "baseLocationCode": baseLocationCode,
      };
}

ThcDepartureSubmitResponse thcDepartureSubmitResponseFromJson(String str) =>
    ThcDepartureSubmitResponse.fromJson(json.decode(str));

class ThcDepartureSubmitResponse {
  ThcDepartureSubmitResponse({
    this.statusCode,
    this.status,
    this.data,
    this.errors,
    this.metaData,
    this.message,
  });

  final int? statusCode;
  final int? status;
  final dynamic data;
  final dynamic errors;
  final dynamic metaData;
  final String? message;

  factory ThcDepartureSubmitResponse.fromJson(Map<String, dynamic> json) =>
      ThcDepartureSubmitResponse(
        statusCode: json["statusCode"],
        status: json["status"],
        data: json["data"],
        errors: json["errors"],
        metaData: json["metaData"],
        message: json["message"],
      );
}
