import 'package:sovangels/features/chatting_section/Model/chat_list_model.dart';

class ChatMessagesModel {
  bool? status;
  String? message;
  List<ChatMessageModel>? data;

  ChatMessagesModel({this.status, this.message, this.data});

  ChatMessagesModel.fromJson(Map<String, dynamic> json, [String? myUserId]) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <ChatMessageModel>[];
      json['data'].forEach((v) {
        data!.add(ChatMessageModel.fromJson(v, myUserId));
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

class ChatMessageModel {
  String? sId;
  String? chatRoomId;
  MessageSender? sender;
  String? message;
  String? messageType;
  bool? isRead;
  String? createdAt;
  String? updatedAt;
  int? iV;

  // Helper properties for UI compatibility
  String? get text => message;
  bool? isMe;
  DateTime? get time {
    if (createdAt != null) {
      try {
        // Parse UTC time and convert to local time
        return DateTime.parse(createdAt!).toLocal();
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  ChatMessageModel({
    this.sId,
    this.chatRoomId,
    this.sender,
    this.message,
    this.messageType,
    this.isRead,
    this.createdAt,
    this.updatedAt,
    this.iV,
    this.isMe,
  });

  ChatMessageModel.fromJson(Map<String, dynamic> json, [String? myUserId]) {
    sId = json['_id'];
    chatRoomId = json['chatRoomId'];
    sender = json['sender'] != null
        ? MessageSender.fromJson(json['sender'])
        : null;
    message = json['message'];
    messageType = json['messageType'];
    isRead = json['isRead'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];

    // Determine if message is from current user
    if (myUserId != null && sender != null) {
      isMe = sender!.sId == myUserId;
    }
  }

  // Factory constructor for creating from socket messages
  factory ChatMessageModel.fromSocketMessage({
    required String text,
    required bool isMe,
    required DateTime time,
  }) {
    return ChatMessageModel(
      message: text,
      isMe: isMe,
      createdAt: time.toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['chatRoomId'] = chatRoomId;
    if (sender != null) {
      data['sender'] = sender!.toJson();
    }
    data['message'] = message;
    data['messageType'] = messageType;
    data['isRead'] = isRead;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}

class MessageSender {
  String? sId;
  String? fullName;
  ProfilePicture? profilePicture;

  MessageSender({this.sId, this.fullName, this.profilePicture});

  MessageSender.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    fullName = json['fullName'];
    profilePicture = json['profilePicture'] != null
        ? ProfilePicture.fromJson(
            json['profilePicture'] as Map<String, dynamic>,
          )
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['fullName'] = fullName;
    if (profilePicture != null) {
      data['profilePicture'] = profilePicture!.toJson();
    }
    return data;
  }
}
