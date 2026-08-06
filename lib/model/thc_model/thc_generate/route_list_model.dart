import 'dart:convert';

RouteListResponse routeListResponseFromJson(String str) => RouteListResponse.fromJson(json.decode(str));

class RouteListResponse {
  int statusCode;
  int status;
  RouteListData data;
  dynamic errors;
  String message;

  RouteListResponse({
    required this.statusCode,
    required this.status,
    required this.data,
    this.errors,
    required this.message,
  });

  factory RouteListResponse.fromJson(Map<String, dynamic> json) => RouteListResponse(
    statusCode: json["statusCode"] ?? 0,
    status: json["status"] ?? 0,
    data: RouteListData.fromJson(json["data"] ?? {}),
    errors: json["errors"],
    message: json["message"] ?? "",
  );
}

class RouteListData {
  List<RouteItem> myRouteCodes;

  RouteListData({
    required this.myRouteCodes,
  });

  factory RouteListData.fromJson(Map<String, dynamic> json) => RouteListData(
    myRouteCodes: json["myRouteCodes"] != null 
        ? List<RouteItem>.from(json["myRouteCodes"].map((x) => RouteItem.fromJson(x)))
        : [],
  );
}

class RouteItem {
  String myRouteCode;
  String myRouteName;

  RouteItem({
    required this.myRouteCode,
    required this.myRouteName,
  });

  factory RouteItem.fromJson(Map<String, dynamic> json) => RouteItem(
    myRouteCode: json["myRouteCode"] ?? "",
    myRouteName: json["myRouteName"] ?? "",
  );
}
