import 'dart:convert';

EWayBillDetailsResponse eWayBillDetailsResponseFromJson(String str) =>
    EWayBillDetailsResponse.fromJson(json.decode(str));

String eWayBillDetailsResponseToJson(EWayBillDetailsResponse data) =>
    json.encode(data.toJson());

class EWayBillDetailsResponse {
  final int statusCode;
  final int status;
  final EWayBillData data;
  final dynamic errors;
  final dynamic metaData;
  final String message;

  EWayBillDetailsResponse({
    required this.statusCode,
    required this.status,
    required this.data,
    this.errors,
    this.metaData,
    required this.message,
  });

  factory EWayBillDetailsResponse.fromJson(Map<String, dynamic> json) =>
      EWayBillDetailsResponse(
        statusCode: json["statusCode"] ?? 0,
        status: json["status"] ?? 0,
        data: EWayBillData.fromJson(json["data"] ?? {}),
        errors: json["errors"],
        metaData: json["metaData"],
        message: json["message"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "status": status,
        "data": data.toJson(),
        "errors": errors,
        "metaData": metaData,
        "message": message,
      };
}

class EWayBillData {
  final int status;
  final String message;
  final String partyCode;
  final String partyName;
  final String invno;
  final String invdt;
  final double decval;
  final String eWayBillExpiredDate;
  final double eWayInvoicevalue;
  final String eWayBillInvoiceDate;
  final String fromCity;
  final String toCity;
  final String paybas;
  final String ewaybillNo;
  final dynamic pincode;
  final dynamic odaCategory;
  final String destcd;
  final String transMode;
  final String volYn;
  final String csgncd;
  final String csgnm;
  final String csgnAdd;
  final String csgecd;
  final String csgenm;
  final String csgeAdd;
  final dynamic toPincode;
  final dynamic area;

  EWayBillData({
    required this.status,
    required this.message,
    required this.partyCode,
    required this.partyName,
    required this.invno,
    required this.invdt,
    required this.decval,
    required this.eWayBillExpiredDate,
    required this.eWayInvoicevalue,
    required this.eWayBillInvoiceDate,
    required this.fromCity,
    required this.toCity,
    required this.paybas,
    required this.ewaybillNo,
    this.pincode,
    this.odaCategory,
    required this.destcd,
    required this.transMode,
    required this.volYn,
    required this.csgncd,
    required this.csgnm,
    required this.csgnAdd,
    required this.csgecd,
    required this.csgenm,
    required this.csgeAdd,
    this.toPincode,
    this.area,
  });

  factory EWayBillData.fromJson(Map<String, dynamic> json) => EWayBillData(
        status: json["status"] ?? 0,
        message: json["message"] ?? "",
        partyCode: json["partyCode"] ?? "",
        partyName: json["partyName"] ?? "",
        invno: json["invno"] ?? "",
        invdt: json["invdt"] ?? "",
        decval: (json["decval"] ?? 0).toDouble(),
        eWayBillExpiredDate: json["eWayBillExpiredDate"] ?? "",
        eWayInvoicevalue: (json["eWayInvoicevalue"] ?? 0).toDouble(),
        eWayBillInvoiceDate: json["eWayBillInvoiceDate"] ?? "",
        fromCity: json["fromCity"] ?? "",
        toCity: json["toCity"] ?? "",
        paybas: json["paybas"] ?? "",
        ewaybillNo: json["ewaybillNo"] ?? "",
        pincode: json["pincode"],
        odaCategory: json["odaCategory"],
        destcd: json["destcd"] ?? "",
        transMode: json["transMode"] ?? "",
        volYn: json["vol_yn"] ?? "",
        csgncd: json["csgncd"] ?? "",
        csgnm: json["csgnm"] ?? "",
        csgnAdd: json["csgnAdd"] ?? "",
        csgecd: json["csgecd"] ?? "",
        csgenm: json["csgenm"] ?? "",
        csgeAdd: json["csgeAdd"] ?? "",
        toPincode: json["toPincode"],
        area: json["area"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "partyCode": partyCode,
        "partyName": partyName,
        "invno": invno,
        "invdt": invdt,
        "decval": decval,
        "eWayBillExpiredDate": eWayBillExpiredDate,
        "eWayInvoicevalue": eWayInvoicevalue,
        "eWayBillInvoiceDate": eWayBillInvoiceDate,
        "fromCity": fromCity,
        "toCity": toCity,
        "paybas": paybas,
        "ewaybillNo": ewaybillNo,
        "pincode": pincode,
        "odaCategory": odaCategory,
        "destcd": destcd,
        "transMode": transMode,
        "vol_yn": volYn,
        "csgncd": csgncd,
        "csgnm": csgnm,
        "csgnAdd": csgnAdd,
        "csgecd": csgecd,
        "csgenm": csgenm,
        "csgeAdd": csgeAdd,
        "toPincode": toPincode,
        "area": area,
      };
}
