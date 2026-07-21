import 'dart:convert';

GetCompanyModel getCompanyModelFromJson(String str) => GetCompanyModel.fromJson(json.decode(str));

String getCompanyModelToJson(GetCompanyModel data) => json.encode(data.toJson());

class GetCompanyModel {
  GetCompanyModel({
    required this.statusCode,
    required this.status,
    required this.data,
  });

  final int statusCode;
  final int status;
  final List<CompanyList> data;

  factory GetCompanyModel.fromJson(Map<String, dynamic> json) => GetCompanyModel(
        statusCode: json["statusCode"],
        status: json["status"],
        data: List<CompanyList>.from(json["data"].map((x) => CompanyList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "status": status,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class CompanyList {
  CompanyList({
    required this.companyCode,
    required this.companyName,
  });

  final String companyCode;
  final String companyName;

  factory CompanyList.fromJson(Map<String, dynamic> json) => CompanyList(
        companyCode: json["companY_CODE"] ?? '',
        companyName: json["companY_NAME"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "companY_CODE": companyCode,
        "companY_NAME": companyName,
      };
}
