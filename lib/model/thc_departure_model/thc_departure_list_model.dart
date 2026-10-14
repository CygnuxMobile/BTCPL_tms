import 'dart:convert';

ThcDepartureListModel thcDepartureListModelFromJson(String str) =>
    ThcDepartureListModel.fromJson(json.decode(str));

String thcDepartureListModelToJson(ThcDepartureListModel data) =>
    json.encode(data.toJson());

class ThcDepartureListModel {
  ThcDepartureListModel({
    this.statusCode,
    this.status,
    this.data,
    this.errors,
    this.metaData,
    this.message,
  });

  final int? statusCode;
  final int? status;
  final List<ThcDepartureItem>? data;
  final dynamic errors;
  final dynamic metaData;
  final String? message;

  factory ThcDepartureListModel.fromJson(Map<String, dynamic> json) =>
      ThcDepartureListModel(
        statusCode: json["statusCode"],
        status: json["status"],
        data: json["data"] == null
            ? []
            : List<ThcDepartureItem>.from(
                json["data"]!.map((x) => ThcDepartureItem.fromJson(x))),
        errors: json["errors"],
        metaData: json["metaData"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "status": status,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "errors": errors,
        "metaData": metaData,
        "message": message,
      };
}

class ThcDepartureItem {
  ThcDepartureItem({
    this.thcno,
    this.thcbr,
    this.thCDate,
  });

  final String? thcno;
  final String? thcbr;
  final String? thCDate;

  factory ThcDepartureItem.fromJson(Map<String, dynamic> json) =>
      ThcDepartureItem(
        thcno: json["thcno"],
        thcbr: json["thcbr"],
        thCDate: json["thC_Date"] ?? json["thcDate"] ?? json["thcdt"],
      );

  Map<String, dynamic> toJson() => {
        "thcno": thcno,
        "thcbr": thcbr,
        "thC_Date": thCDate,
      };
}
