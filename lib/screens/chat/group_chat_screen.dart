import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/trip_provider.dart';
import '../../data/models/chat_message.dart';
import '../../widgets/common/participant_avatar.dart';

class GroupChatScreen extends StatefulWidget {
  final String tripId;
  const GroupChatScreen({super.key, required this.tripId});
  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final _messageController = TextEditingController();
  @override
  void dispose() { _messageController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(builder: (context, provider, _) {
      // Global mode: use first trip with messages, or first trip
      final isGlobal = widget.tripId.isEmpty;
      final trip = isGlobal ? provider.getFirstTrip() : provider.getTripById(widget.tripId);

      if (trip == null) {
        return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('💬', style: TextStyle(fontSize: 48)), const SizedBox(height: 12),
          Text('Create a trip to start chatting!', style: TextStyle(color: AppConstants.textMuted, fontSize: 14)),
        ]))));
      }

      final messages = trip.chatMessages;
      final effectiveTripId = trip.id;

      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(backgroundColor: Theme.of(context).scaffoldBackgroundColor, elevation: 0,
          leading: isGlobal ? null : IconButton(
            icon: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: AppConstants.surfaceGrey, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back_rounded, size: 20)), onPressed: () => Navigator.pop(context)),
          title: Row(children: [
            CircleAvatar(radius: 18, backgroundImage: CachedNetworkImageProvider(trip.coverImage)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${trip.name} Chat', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text('${trip.participants.length} participants', style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary)),
            ])),
          ]), centerTitle: false),
        body: Column(children: [
          Expanded(child: messages.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('💬', style: TextStyle(fontSize: 48)), const SizedBox(height: 12),
                Text('Start the conversation!', style: TextStyle(color: AppConstants.textMuted, fontSize: 14))]))
            : ListView.builder(padding: const EdgeInsets.all(16), reverse: true, itemCount: messages.length,
                itemBuilder: (c, i) {
                  final message = messages[messages.length - 1 - i];
                  final isMe = message.senderId == provider.currentUserId;
                  return Align(alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(margin: const EdgeInsets.only(bottom: 12),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                        if (!isMe) ...[ParticipantAvatar(name: message.senderName, size: 28), const SizedBox(width: 8)],
                        Flexible(child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(color: isMe ? AppConstants.primaryPurple : Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.only(topLeft: const Radius.circular(16), topRight: const Radius.circular(16),
                              bottomLeft: isMe ? const Radius.circular(16) : Radius.zero, bottomRight: isMe ? Radius.zero : const Radius.circular(16))),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            if (!isMe) Text(message.senderName, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppConstants.primaryPurple)),
                            if (!isMe) const SizedBox(height: 3),
                            Text(message.message, style: TextStyle(color: isMe ? Colors.white : Theme.of(context).colorScheme.onSurface, fontSize: 14)),
                          ]))),
                      ])).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05));
                })),

          // Input
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, boxShadow: Theme.of(context).brightness == Brightness.dark ? AppConstants.darkSoftShadow : AppConstants.softShadow),
            child: Row(children: [
              Expanded(child: Container(decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(24)),
                child: TextField(controller: _messageController,
                  decoration: const InputDecoration(hintText: 'Type a message...', border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10))))),
              const SizedBox(width: 8),
              Container(decoration: BoxDecoration(gradient: AppConstants.primaryGradient, shape: BoxShape.circle, boxShadow: AppConstants.purpleShadow),
                child: IconButton(icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  onPressed: () {
                    if (_messageController.text.trim().isNotEmpty) {
                      provider.addChatMessage(effectiveTripId, ChatMessage(
                        id: const Uuid().v4(), tripId: effectiveTripId,
                        senderId: provider.currentUserId, senderName: provider.currentUserName,
                        message: _messageController.text.trim(), timestamp: DateTime.now()));
                      _messageController.clear();
                    }
                  })),
            ])),
        ]),
      );
    });
  }
}
