class ChatListModel {
  bool? status;
  String? message;
  List<ChatDataModel> data;

  ChatListModel({
    this.status,
    this.message,
    this.data = const [],
  });

  factory ChatListModel.fromJson(Map<String, dynamic> json) {
    return ChatListModel(
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => ChatDataModel.fromJson(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    'data': data.map((e) => e.toJson()).toList(),
  };
}


class ChatDataModel {
  String? id;
  List<Participants> participants;
  String? sosId;
  String? chatRoomId;
  String? status;
  String? lastMessage;
  String? lastMessageAt;
  String? createdAt;
  String? updatedAt;
  int? version;

  ChatDataModel({
    this.id,
    this.participants = const [],
    this.sosId,
    this.chatRoomId,
    this.status,
    this.lastMessage,
    this.lastMessageAt,
    this.createdAt,
    this.updatedAt,
    this.version,
  });

  factory ChatDataModel.fromJson(Map<String, dynamic> json) {
    return ChatDataModel(
      id: json['_id'],
      participants: (json['participants'] as List<dynamic>?)
          ?.map((e) => Participants.fromJson(e))
          .toList() ??
          [],
      sosId: json['sosId'],
      chatRoomId: json['chatRoomId'],
      status: json['status'],
      lastMessage: json['lastMessage'],
      lastMessageAt: json['lastMessageAt'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      version: json['__v'],
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'participants': participants.map((e) => e.toJson()).toList(),
    'sosId': sosId,
    'chatRoomId': chatRoomId,
    'status': status,
    'lastMessage': lastMessage,
    'lastMessageAt': lastMessageAt,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    '__v': version,
  };
}

class Participants {
  String? userId;
  String? fullName;
  String? email;
  ProfilePicture? profilePicture;
  int? score;
  int? trustScorePercent;

  Participants({
    this.userId,
    this.fullName,
    this.email,
    this.profilePicture,
    this.score,
    this.trustScorePercent,
  });

  factory Participants.fromJson(Map<String, dynamic> json) {
    return Participants(
      userId: json['_id'],
      fullName: json['fullName'],
      email: json['email'],
      score: json['score'],
      trustScorePercent: json['trustScorePercent'],
      profilePicture: json['profilePicture'] != null
          ? ProfilePicture.fromJson(json['profilePicture'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': userId,
    'fullName': fullName,
    'email': email,
    'score': score,
    'trustScorePercent': trustScorePercent,
    if (profilePicture != null)
      'profilePicture': profilePicture!.toJson(),
  };
}

class ProfilePicture {
  String? url;
  String? key;
  String? fileName;
  String? mimeType;
  int? sizeBytes;

  ProfilePicture({
    this.url,
    this.key,
    this.fileName,
    this.mimeType,
    this.sizeBytes,
  });

  factory ProfilePicture.fromJson(Map<String, dynamic> json) {
    return ProfilePicture(
      url: json['url'],
      key: json['key'],
      fileName: json['fileName'],
      mimeType: json['mimeType'],
      sizeBytes: json['sizeBytes'],
    );
  }

  Map<String, dynamic> toJson() => {
    'url': url,
    'key': key,
    'fileName': fileName,
    'mimeType': mimeType,
    'sizeBytes': sizeBytes,
  };
}



