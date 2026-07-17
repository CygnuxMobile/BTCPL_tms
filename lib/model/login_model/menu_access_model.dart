import 'dart:convert';

MenuAccessResponse menuAccessResponseFromJson(String str) => MenuAccessResponse.fromJson(json.decode(str));

String menuAccessResponseToJson(MenuAccessResponse data) => json.encode(data.toJson());

class MenuAccessResponse {
    int statusCode;
    int status;
    List<MenuAccessItem> data;
    dynamic errors;
    dynamic metaData;
    String message;

    MenuAccessResponse({
        required this.statusCode,
        required this.status,
        required this.data,
        this.errors,
        this.metaData,
        required this.message,
    });

    factory MenuAccessResponse.fromJson(Map<String, dynamic> json) => MenuAccessResponse(
        statusCode: json["statusCode"] ?? 0,
        status: json["status"] ?? 0,
        data: json["data"] != null ? List<MenuAccessItem>.from(json["data"].map((x) => MenuAccessItem.fromJson(x))) : [],
        errors: json["errors"],
        metaData: json["metaData"],
        message: json["message"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "status": status,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "errors": errors,
        "metaData": metaData,
        "message": message,
    };
}

class MenuAccessItem {
    String userId;
    String menuId;
    String menuName;
    bool hasAccess;

    MenuAccessItem({
        required this.userId,
        required this.menuId,
        required this.menuName,
        required this.hasAccess,
    });

    factory MenuAccessItem.fromJson(Map<String, dynamic> json) => MenuAccessItem(
        userId: json["userId"] ?? "",
        menuId: json["menuId"] ?? "",
        menuName: json["menuName"] ?? "",
        hasAccess: json["hasAccess"] ?? false,
    );

    Map<String, dynamic> toJson() => {
        "userId": userId,
        "menuId": menuId,
        "menuName": menuName,
        "hasAccess": hasAccess,
    };
}
