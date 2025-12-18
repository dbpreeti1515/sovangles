import 'dart:developer';

import 'package:socket_io_client/socket_io_client.dart' as io;

class ChatService {
  late io.Socket socket;
  bool isConnected = false;
  String? userId;
  String? _groupId;

  final List<Map<String, String>> _pendingMessages =
      []; // Store messages when not connected

  void initializeSocket(String userId, String groupId) {
    this.userId = userId;
    _groupId = groupId;

    log("🔌 Initializing socket for $userId with group $groupId");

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
      log("✅ Socket connected. Rejoining group $_groupId");
      _joinGroup();
    });

    socket.onDisconnect((reason) {
      isConnected = false;
      log("❌ Disconnected: $reason");
      // Optionally show connection status in the UI
    });

    socket.on('reconnect', (_) {
      log("🔁 Reconnected to socket. Rejoining group...");
      _joinGroup();
    });

    socket.on('joinedGroup', (data) {
      log("📥 Joined group successfully: $data");
    });

    socket.on('connect_error', (err) {
      socket
          .connect(); // Retry the connection by calling the socket connect method again

      log("🚫 Connection error: $err");
      // Implement more specific error messages as needed
    });

    socket.on('errorMessage', (data) {
      log("⚠️ Error from server: $data");
      // Handle any error responses from the server
    });

    socket.on('newMessage', (data) {
      log("📩 New message received: $data");
      _handleNewMessage(data);
    });

    socket.on('connect_timeout', (_) {
      log("⏱ Connection timeout reached.");
      // Optionally display a timeout message or retry button in UI
    });
  }

  // Join the group after socket is connected
  void _joinGroup() {
    if (_groupId != null && isConnected) {
      socket.emit('joinGroup', _groupId);
    }
  }

  // Function to handle receiving new messages
  void _handleNewMessage(Map<String, dynamic> data) {
    // Process the incoming message here
    log("💬 Received new message: ${data['text']}");
    // You can add message to a message list and update UI
  }

  // Send a message to the group
  bool sendMessage(String groupId, String text) {
    if (isConnected) {
      socket.emit('sendMessage', {'groupId': groupId, 'text': text});
      log("📤 Sent: $text to $groupId");
      return true; // Return true when the message is sent successfully
    } else {
      log("⚠️ Socket not connected. Storing message to send later.");
      _pendingMessages.add({'groupId': groupId, 'text': text});
      return false; // Return false when the socket is not connected
    }
  }

  // Retry sending pending messages once reconnected
  void _retryPendingMessages() {
    for (var msg in _pendingMessages) {
      socket.emit('sendMessage', msg);
    }
    _pendingMessages.clear();
  }

  // Dispose of the socket connection
  void dispose() {
    socket.dispose();
  }

  // Handle socket reconnection attempts and retry sending queued messages
  void handleReconnection() {
    socket.on('reconnect', (_) {
      log("🔁 Reconnected to socket.");
      _retryPendingMessages(); // Send all pending messages after reconnect
    });
  }

  // Track socket connection state
  bool isSocketConnected() {
    return isConnected;
  }
}
