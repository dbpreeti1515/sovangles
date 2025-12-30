class ChatListModel {
  bool? status;
  String? message;
  List<ChatDataModel>? data;

  ChatListModel({this.status, this.message, this.data});

  ChatListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <ChatDataModel>[];
      json['data'].forEach((v) {
        data!.add(new ChatDataModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ChatDataModel {
  String? sId;
  List<Participants>? participants;
  String? sosId;
  String? chatRoomId;
  String? status;
  String? lastMessage;
  String? lastMessageAt;
  String? createdAt;
  String? updatedAt;
  int? iV;

  ChatDataModel(
      {this.sId,
      this.participants,
      this.sosId,
      this.chatRoomId,
      this.status,
      this.lastMessage,
      this.lastMessageAt,
      this.createdAt,
      this.updatedAt,
      this.iV});

  ChatDataModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    if (json['participants'] != null) {
      participants = <Participants>[];
      json['participants'].forEach((v) {
        participants!.add(new Participants.fromJson(v));
      });
    }
    sosId = json['sosId'];
    chatRoomId = json['chatRoomId'];
    status = json['status'];
    lastMessage = json['lastMessage'];
    lastMessageAt = json['lastMessageAt'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    if (this.participants != null) {
      data['participants'] = this.participants!.map((v) => v.toJson()).toList();
    }
    data['sosId'] = this.sosId;
    data['chatRoomId'] = this.chatRoomId;
    data['status'] = this.status;
    data['lastMessage'] = this.lastMessage;
    data['lastMessageAt'] = this.lastMessageAt;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    return data;
  }
}

class Participants {
  String? sId;
  String? fullName;
  String? email;
  ProfilePicture? profilePicture;

  Participants({this.sId, this.fullName, this.email, this.profilePicture});

  Participants.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    fullName = json['fullName'];
    email = json['email'];
    profilePicture = json['profilePicture'] != null
        ? new ProfilePicture.fromJson(json['profilePicture'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['fullName'] = this.fullName;
    data['email'] = this.email;
    if (this.profilePicture != null) {
      data['profilePicture'] = this.profilePicture!.toJson();
    }
    return data;
  }
}

class ProfilePicture {
  String? url;
  String? key;
  String? fileName;
  String? mimeType;
  int? sizeBytes;

  ProfilePicture(
      {this.url, this.key, this.fileName, this.mimeType, this.sizeBytes});

  ProfilePicture.fromJson(Map<String, dynamic> json) {
    url = json['url'];
    key = json['key'];
    fileName = json['fileName'];
    mimeType = json['mimeType'];
    sizeBytes = json['sizeBytes'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['url'] = this.url;
    data['key'] = this.key;
    data['fileName'] = this.fileName;
    data['mimeType'] = this.mimeType;
    data['sizeBytes'] = this.sizeBytes;
    return data;
  }
}

