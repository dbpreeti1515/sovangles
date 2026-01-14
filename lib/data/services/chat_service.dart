import 'dart:async';
import 'dart:developer';

import 'package:socket_io_client/socket_io_client.dart' as io;

class ChatService {
  late io.Socket socket;
  bool isConnected = false;
  String? userId;
  String? _chatRoomId;
  String? _otherUserId;

  ChatService._internal();
  static final ChatService instance = ChatService._internal();
  factory ChatService() => instance;

  // Callbacks for UI updates
  Function(String fromUserId)? onChatRequestReceived;
  Function(String chatRoomId)? onChatStarted;
  Function(String message, String fromUserId)? onMessageReceived;
  Function(Map<String, dynamic>)? onSosCancelled;
  Function(Map<String, dynamic>)? onSosLocationReceived;
  Function(Map<String, dynamic>)? onSosEnded;
  Function(Map<String, dynamic>)? onChatEnded;

  final List<Map<String, dynamic>> _pendingMessages =
      []; // Store messages when not connected

  void initializeSocket(String userId) {
    if (this.userId == userId && isConnected) {
      log("🔌 Socket already initialized and connected for $userId");
      return;
    }

    if (this.userId != null && this.userId != userId) {
      log(
        "🔌 Switching user from ${this.userId} to $userId. Disposing old socket.",
      );
      socket.dispose();
      isConnected = false;
    }

    this.userId = userId;
    log("🔌 Initializing socket for $userId");

    socket = io.io(
      "https://sovangels-7zaau.ondigitalocean.app", // swap with server urls
      io.OptionBuilder()
          .setTransports(['websocket']) // Use WebSocket transport only
          .setExtraHeaders({'userId': userId}) // Send user ID as a header
          .enableReconnection() // Enable auto-reconnection
          .setReconnectionDelay(2000) // Set reconnection delay to 2 seconds
          .setTimeout(5000) // Timeout set to 5 seconds for connection
          .build(),
    );

    _setupListeners();
    socket.connect();
  }

  // Set up socket listeners
  void _setupListeners() {
    socket.onConnect((_) {
      isConnected = true;
      log("✅ Socket connected. Joining with userId: $userId");
      _join();

      _connectCompleter?.complete();
      _connectCompleter = null;
    });

    socket.onDisconnect((reason) {
      isConnected = false;
      log("❌ Disconnected: $reason");
      // Optionally show connection status in the UI
    });

    socket.on('reconnect', (_) {
      log(
        "🔁 Reconnected to socket. Rejoining and retrying pending messages...",
      );
      _join();
      _retryPendingMessages();
    });

    // Listen for chat request received
    socket.on('chat-request-received', (data) {
      final fromUserId = data['fromUserId'] as String?;
      if (fromUserId != null) {
        _otherUserId = fromUserId;
        log("📥 Chat request received from: $fromUserId");
        onChatRequestReceived?.call(fromUserId);
      }
    });

    // Listen for chat started
    socket.on('chat-started', (data) {
      final chatRoomId = data['chatRoomId'] as String?;
      if (chatRoomId != null) {
        _chatRoomId = chatRoomId;
        log("💬 Chat started with room ID: $chatRoomId");
        onChatStarted?.call(chatRoomId);
      }
    });

    // Listen for incoming messages
    socket.on('receive-message', (data) {
      final message = data['message'] as String?;
      final fromUserId = data['fromUserId'] as String?;
      if (message != null && fromUserId != null) {
        log("📩 New message received from $fromUserId: $message");
        _handleNewMessage(message, fromUserId);
      }
    });

    // Listen for SOS cancelled event
    socket.on('sos-cancelled', (data) {
      try {
        final eventPayload = data as Map<String, dynamic>?;
        if (eventPayload != null) {
          final sosId = eventPayload['sosId'] as String?;
          final cancelledBy = eventPayload['cancelledBy'] as String?;
          final reason = eventPayload['reason'] as String?;

          log(
            "🚫 SOS with ID $sosId was cancelled by $cancelledBy. Reason: $reason",
          );
          onSosCancelled?.call(eventPayload);
        }
      } catch (err) {
        log("❌ Error handling sos-cancelled event: $err");
      }
    });

    // Listen for chat ended event
    socket.on('chat-ended', (data) {
      try {
        final eventPayload = data as Map<String, dynamic>?;
        if (eventPayload != null) {
          final sosId = eventPayload['sosId'] as String?;
          final chatRoomId = eventPayload['chatRoomId'] as String?;
          final status = eventPayload['status'] as String?;

          log(
            "🔚 Chat ended for SOS $sosId in room $chatRoomId. Status: $status",
          );
          onChatEnded?.call(eventPayload);
        }
      } catch (err) {
        log("❌ Error handling chat-ended event: $err");
      }
    });

    // Listen for SOS location updates
    socket.on('sos-location', (data) {
      try {
        final eventPayload = data as Map<String, dynamic>?;
        if (eventPayload != null) {
          log("📍 SOS location update received for ${eventPayload['sosId']}");
          onSosLocationReceived?.call(eventPayload);
        }
      } catch (err) {
        log("❌ Error handling sos-location event: $err");
      }
    });

    // Listen for SOS ended event
    socket.on('sos-ended', (data) {
      try {
        final eventPayload = data as Map<String, dynamic>?;
        if (eventPayload != null) {
          log("🏁 SOS ended update received for ${eventPayload['sosId']}");
          onSosEnded?.call(eventPayload);
        }
      } catch (err) {
        log("❌ Error handling sos-ended event: $err");
      }
    });

    socket.on('connect_error', (err) {
      socket
          .connect(); // Retry the connection by calling the socket connect method again

      log("🚫 Connection error: $err");
      // Implement more specific error messages as needed
    });

    socket.on('connect_timeout', (_) {
      log("⏱ Connection timeout reached.");
      // Optionally display a timeout message or retry button in UI
    });
  }

  // Join socket with userId
  void _join() {
    if (userId != null && isConnected) {
      socket.emit('join', {'userId': userId});
      log("👋 Joined socket with userId: $userId");
    }
  }

  void joinChatRoom(String chatRoomId) {
    if (!isConnected) {
      log("❌ Socket not connected, cannot join room");
      return;
    }

    _chatRoomId = chatRoomId;

    socket.emit('join-chat-room', {'chatRoomId': chatRoomId, 'userId': userId});

    log("✅ Joined chat room: $chatRoomId");
  }

  void sosJoin(String userId, String sosId) {
    if (isConnected && userId != null) {
      socket.emit('sos-join', {'sosId': sosId, 'userId': userId});
      log("🆘 Joined SOS room: $sosId");
    }
  }

  void sosLeave(String sosId) {
    if (isConnected) {
      socket.emit('sos-leave', {'sosId': sosId});
      log("🚪 Left SOS room: $sosId");
    }
  }

  // Accept chat request
  void acceptChat(String fromUserId, String chatRoomId) {
    if (isConnected && userId != null) {
      socket.emit('chat-accepted', {
        'fromUserId': fromUserId,
        'toUserId': userId,
        'chatRoomId': chatRoomId,
      });
      _chatRoomId = chatRoomId;
      _otherUserId = fromUserId;
      log("✅ Chat accepted with $fromUserId in room $chatRoomId");
    }
  }

  void sendChatRequest(String toUserId, String sosId) {
    if (isConnected && userId != null) {
      socket.emit('chat-request', {
        'fromUserId': userId,
        'toUserId': toUserId,
        'sosId': sosId,
      });
      log("🔌 Sent chat request to $toUserId for sos $sosId");
    } else {
      log(
        "🔌 Sent chat request not connected $toUserId for sos $sosId and $isConnected",
      );
    }
  }

  Completer<void>? _connectCompleter;

  Future<void> waitUntilConnected({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (isConnected) return Future.value();

    _connectCompleter ??= Completer<void>();

    // Add timeout to prevent indefinite waiting when offline
    try {
      await _connectCompleter!.future.timeout(
        timeout,
        onTimeout: () {
          log(
            "⏱ Socket connection timeout after ${timeout.inSeconds}s. Proceeding anyway.",
          );
          _connectCompleter = null; // Reset completer for next attempt
          // Don't throw error, just return - app should continue
        },
      );
    } catch (e) {
      log("⚠️ Error waiting for socket connection: $e");
      _connectCompleter = null;
      // Don't rethrow - allow app to continue
    }
  }

  // Function to handle receiving new messages
  void _handleNewMessage(String message, String fromUserId) {
    // Process the incoming message here
    log("💬 Received new message from $fromUserId: $message");
    // Call the callback to update UI
    onMessageReceived?.call(message, fromUserId);
  }

  // Send a message to the chat room
  bool sendMessage(String message, String chatRoomId) {
    if (isConnected && userId != null) {
      socket.emit('send-message', {
        'chatRoomId': chatRoomId,
        'message': message,
        'fromUserId': userId,
      });
      _chatRoomId = chatRoomId;
      log("📤 Sent: $message to room $_chatRoomId");
      return true; // Return true when the message is sent successfully
    } else {
      log(
        "⚠️ Socket not connected or chat room not set. Storing message to send later.",
      );
      _pendingMessages.add({
        'chatRoomId': _chatRoomId,
        'message': message,
        'fromUserId': userId,
      });
      return false; // Return false when the socket is not connected
    }
  }

  // Retry sending pending messages once reconnected
  void _retryPendingMessages() {
    for (var msg in _pendingMessages) {
      socket.emit('send-message', msg);
    }
    _pendingMessages.clear();
  }

  // Dispose of the socket connection
  void dispose() {
    socket.dispose();
  }

  // Track socket connection state
  bool isSocketConnected() {
    return isConnected;
  }

  // Get current chat room ID
  String? get chatRoomId => _chatRoomId;

  // Get other user ID
  String? get otherUserId => _otherUserId;
}
