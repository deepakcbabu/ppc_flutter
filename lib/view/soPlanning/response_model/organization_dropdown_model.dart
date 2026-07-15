// ignore_for_file: prefer_collection_literals

class OrganizationDropDownResponseData {
  List<OrganizationList>? organizationList;

  OrganizationDropDownResponseData({this.organizationList});

  OrganizationDropDownResponseData.fromJson(Map<String, dynamic> json) {
    final list = json['organizationList'] ??
        json['organisationList'] ??
        json['orgList'] ??
        json['organizationPartyList'];
    if (list is List) {
      organizationList = <OrganizationList>[];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          organizationList!.add(OrganizationList.fromJson(item));
        } else if (item is Map) {
          organizationList!
              .add(OrganizationList.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (organizationList != null) {
      data['organizationList'] =
          organizationList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class OrganizationList {
  String? organizationId;
  String? organizationName;

  OrganizationList({this.organizationId, this.organizationName});

  OrganizationList.fromJson(Map<String, dynamic> json) {
    organizationId = json['organizationId'] ??
        json['orgId'] ??
        json['partyId'] ??
        json['organizationPartyId'];
    organizationName = json['organizationName'] ??
        json['organizationDesc'] ??
        json['orgName'] ??
        json['partyName'] ??
        json['groupName'] ??
        json['groupNameLocal'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['organizationId'] = organizationId;
    data['organizationName'] = organizationName;
    return data;
  }
}
