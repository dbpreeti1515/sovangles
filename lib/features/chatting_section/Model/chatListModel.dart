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
        data!.add(ChatDataModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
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
        participants!.add(Participants.fromJson(v));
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    if (participants != null) {
      data['participants'] = participants!.map((v) => v.toJson()).toList();
    }
    data['sosId'] = sosId;
    data['chatRoomId'] = chatRoomId;
    data['status'] = status;
    data['lastMessage'] = lastMessage;
    data['lastMessageAt'] = lastMessageAt;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}

class Participants {
  String? userId;
  String? fullName;
  String? email;
  ProfilePicture? profilePicture;

  Participants({this.userId, this.fullName, this.email, this.profilePicture});

  Participants.fromJson(Map<String, dynamic> json) {
    userId = json['_id'];
    fullName = json['fullName'];
    email = json['email'];
    profilePicture = json['profilePicture'] != null
        ? ProfilePicture.fromJson(json['profilePicture'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = userId;
    data['fullName'] = fullName;
    data['email'] = email;
    if (profilePicture != null) {
      data['profilePicture'] = profilePicture!.toJson();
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['key'] = key;
    data['fileName'] = fileName;
    data['mimeType'] = mimeType;
    data['sizeBytes'] = sizeBytes;
    return data;
  }
}

