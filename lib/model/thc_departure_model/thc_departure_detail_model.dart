import 'dart:convert';

ThcDepartureDetailModel thcDepartureDetailModelFromJson(String str) =>
    ThcDepartureDetailModel.fromJson(json.decode(str));

String thcDepartureDetailModelToJson(ThcDepartureDetailModel data) =>
    json.encode(data.toJson());

class ThcDepartureDetailModel {
  ThcDepartureDetailModel({
    this.statusCode,
    this.status,
    this.data,
    this.errors,
    this.metaData,
    this.message,
  });

  final int? statusCode;
  final int? status;
  final List<ThcDepartureDetailData>? data;
  final dynamic errors;
  final dynamic metaData;
  final String? message;

  factory ThcDepartureDetailModel.fromJson(Map<String, dynamic> json) =>
      ThcDepartureDetailModel(
        statusCode: json["statusCode"],
        status: json["status"],
        data: json["data"] == null
            ? []
            : List<ThcDepartureDetailData>.from(
                json["data"]!.map((x) => ThcDepartureDetailData.fromJson(x))),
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

class ThcDepartureDetailData {
  ThcDepartureDetailData({
    this.thcno,
    this.thcbr,
    this.thcdt,
    this.sourceHb,
    this.toBhCode,
    this.route,
    this.vehno,
    this.ata,
    this.etd,
    this.outVfs,
    this.sealnoIn,
  });

  final String? thcno;
  final String? thcbr;
  final String? thcdt;
  final String? sourceHb;
  final String? toBhCode;
  final String? route;
  final String? vehno;
  final String? ata;
  final String? etd;
  final dynamic outVfs;
  final String? sealnoIn;

  factory ThcDepartureDetailData.fromJson(Map<String, dynamic> json) =>
      ThcDepartureDetailData(
        thcno: json["thcno"],
        thcbr: json["thcbr"],
        thcdt: json["thcdt"],
        sourceHb: json["sourceHB"],
        toBhCode: json["toBH_Code"],
        route: json["route"],
        vehno: json["vehno"],
        ata: json["ata"],
        etd: json["etd"],
        outVfs: json["outVfs"] ?? json["out_vfs"] ?? json["outVFS"],
        sealnoIn: json["sealno_in"] ?? json["sealno"],
      );

  Map<String, dynamic> toJson() => {
        "thcno": thcno,
        "thcbr": thcbr,
        "thcdt": thcdt,
        "sourceHB": sourceHb,
        "toBH_Code": toBhCode,
        "route": route,
        "vehno": vehno,
        "ata": ata,
        "etd": etd,
        "outVfs": outVfs,
        "sealno_in": sealnoIn,
      };
}
