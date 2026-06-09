import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:whats_app_clone/chat_data.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.name,
    required this.imagePath,
  });

  final String name;
  final String imagePath;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final ImagePicker picker = ImagePicker();

  late List<ChatMessage> messages;

  int? selectedIndex;
  ChatMessage? replyMessage;
  int? editingIndex;
  bool isRecording = false;
  bool cancelRecording = false;

  @override
  void initState() {
    super.initState();
    messages = ChatData.getMessages(widget.name);
    scrollToBottom();
  }

  String getTime() {
    final now = DateTime.now();
    int hour = now.hour;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'م' : 'ص';

    if (hour == 0) {
      hour = 12;
    } else if (hour > 12) {
      hour -= 12;
    }

    return '$hour:$minute $period';
  }

  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void sendText() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      if (editingIndex != null) {
        messages[editingIndex!].text = text;
        editingIndex = null;
        selectedIndex = null;
      } else {
        messages.add(
          ChatMessage(
            isMe: true,
            time: getTime(),
            type: MessageType.text,
            text: text,
            replyText: replyMessage == null
                ? null
                : ChatData.messagePreview(replyMessage!),
          ),
        );
      }

      replyMessage = null;
    });

    messageController.clear();
    scrollToBottom();
  }

  Future<void> sendImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final bytes = await image.readAsBytes();

    setState(() {
      messages.add(
        ChatMessage(
          isMe: true,
          time: getTime(),
          type: MessageType.image,
          mediaBytes: bytes,
          fileName: image.name,
          replyText: replyMessage == null
              ? null
              : ChatData.messagePreview(replyMessage!),
        ),
      );
      replyMessage = null;
    });

    scrollToBottom();
  }

  Future<void> sendVideo() async {
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);
    if (video == null) return;

    setState(() {
      messages.add(
        ChatMessage(
          isMe: true,
          time: getTime(),
          type: MessageType.video,
          fileName: video.name,
          replyText: replyMessage == null
              ? null
              : ChatData.messagePreview(replyMessage!),
        ),
      );
      replyMessage = null;
    });

    scrollToBottom();
  }

  void startRecording() {
    setState(() {
      isRecording = true;
      cancelRecording = false;
    });
  }

  void finishRecording() {
    if (!isRecording) return;

    if (cancelRecording) {
      setState(() {
        isRecording = false;
        cancelRecording = false;
      });
      return;
    }

    final seconds = Random().nextInt(8) + 2;

    setState(() {
      messages.add(
        ChatMessage(
          isMe: true,
          time: getTime(),
          type: MessageType.voice,
          voiceDuration: '0:${seconds.toString().padLeft(2, '0')}',
          replyText: replyMessage == null
              ? null
              : ChatData.messagePreview(replyMessage!),
        ),
      );

      isRecording = false;
      cancelRecording = false;
      replyMessage = null;
    });

    scrollToBottom();
  }

  void deleteSelectedMessage() {
    if (selectedIndex == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff202c33),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.white),
                title: const Text(
                  'حذف',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    messages.removeAt(selectedIndex!);
                    selectedIndex = null;
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text(
                  'حذف لدى الجميع',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    final msg = messages[selectedIndex!];
                    msg.type = MessageType.deleted;
                    msg.text = 'تم حذف هذه الرسالة';
                    selectedIndex = null;
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.close, color: Colors.white70),
                title: const Text(
                  'إلغاء',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    selectedIndex = null;
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void startEditMessage() {
    if (selectedIndex == null) return;

    final message = messages[selectedIndex!];

    if (message.type != MessageType.text || !message.isMe) return;

    setState(() {
      editingIndex = selectedIndex;
      messageController.text = message.text ?? '';
      selectedIndex = null;
    });
  }

  void startReply(ChatMessage message) {
    if (message.type == MessageType.deleted) return;

    setState(() {
      replyMessage = message;
      selectedIndex = null;
    });
  }

  void cancelReplyOrEdit() {
    setState(() {
      replyMessage = null;
      editingIndex = null;
      messageController.clear();
    });
  }

  void selectMessage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void showAttachmentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff202c33),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                attachmentItem(
                  icon: Icons.image,
                  title: 'صورة',
                  color: Colors.purple,
                  onTap: () {
                    Navigator.pop(context);
                    sendImage();
                  },
                ),
                attachmentItem(
                  icon: Icons.videocam,
                  title: 'فيديو',
                  color: Colors.redAccent,
                  onTap: () {
                    Navigator.pop(context);
                    sendVideo();
                  },
                ),
                attachmentItem(
                  icon: Icons.camera_alt,
                  title: 'كاميرا',
                  color: Colors.blue,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget attachmentItem({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color,
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget messageContent(ChatMessage message) {
    if (message.type == MessageType.deleted) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.block, color: Colors.white54, size: 17),
          SizedBox(width: 6),
          Text(
            'تم حذف هذه الرسالة',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 15,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    if (message.type == MessageType.image) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          message.mediaBytes!,
          width: 220,
          height: 230,
          fit: BoxFit.cover,
        ),
      );
    }

    if (message.type == MessageType.video) {
      return Container(
        width: 220,
        height: 135,
        decoration: BoxDecoration(
          color: Colors.black45,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.play_circle_fill, color: Colors.white, size: 58),
            Positioned(
              bottom: 10,
              right: 12,
              left: 12,
              child: Text(
                message.fileName ?? 'Video',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    if (message.type == MessageType.voice) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.play_arrow, color: Colors.white, size: 30),
          Container(
            width: 115,
            height: 24,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: CustomPaint(
              painter: VoiceWavePainter(),
            ),
          ),
          Text(
            message.voiceDuration ?? '0:03',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.mic, color: Color(0xff00a884), size: 19),
        ],
      );
    }

    return Text(
      message.text ?? '',
      textAlign: TextAlign.right,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        height: 1.4,
      ),
    );
  }

  Widget messageBubble(int index) {
    final message = messages[index];
    final isSelected = selectedIndex == index;

    return GestureDetector(
      onLongPress: () => selectMessage(index),
      onDoubleTap: () => selectMessage(index),
      child: Dismissible(
        key: ValueKey(message.hashCode),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async {
          startReply(message);
          return false;
        },
        background: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 25),
          color: Colors.transparent,
          child: const CircleAvatar(
            backgroundColor: Color(0xff00a884),
            child: Icon(Icons.reply, color: Colors.white),
          ),
        ),
        child: Container(
          color: isSelected ? Colors.white.withOpacity(0.10) : Colors.transparent,
          child: Align(
            alignment: message.isMe ? Alignment.centerLeft : Alignment.centerRight,
            child: Stack(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  padding: const EdgeInsets.all(8),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.74,
                  ),
                  decoration: BoxDecoration(
                    color: message.isMe
                        ? const Color(0xff005c4b)
                        : const Color(0xff202c33),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(15),
                      topRight: const Radius.circular(15),
                      bottomLeft:
                          message.isMe ? Radius.zero : const Radius.circular(15),
                      bottomRight:
                          message.isMe ? const Radius.circular(15) : Radius.zero,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (message.replyText != null)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(8),
                            border: const Border(
                              right: BorderSide(
                                color: Color(0xff00a884),
                                width: 4,
                              ),
                            ),
                          ),
                          child: Text(
                            message.replyText!,
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      messageContent(message),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            message.time,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 11,
                            ),
                          ),
                          if (message.isMe &&
                              message.type != MessageType.deleted) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.done_all,
                              color: Color(0xff53bdeb),
                              size: 16,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Positioned(
                    top: 2,
                    right: 2,
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: Color(0xff00a884),
                      child: Icon(Icons.check, color: Colors.white, size: 15),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget replyPreview() {
    if (replyMessage == null && editingIndex == null) {
      return const SizedBox.shrink();
    }

    final title = editingIndex != null ? 'تعديل الرسالة' : 'رد على الرسالة';
    final preview = editingIndex != null
        ? messages[editingIndex!].text ?? ''
        : ChatData.messagePreview(replyMessage!);

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 5, 8, 0),
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        color: Color(0xff202c33),
        border: Border(
          right: BorderSide(color: Color(0xff00a884), width: 4),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: cancelReplyOrEdit,
            icon: const Icon(Icons.close, color: Colors.white70),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xff00a884),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  preview,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget recordingBar() {
    if (!isRecording) return const SizedBox.shrink();

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        if (details.delta.dx < -3) {
          setState(() {
            cancelRecording = true;
          });
        }
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(8, 5, 8, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xff202c33),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(Icons.mic, color: Colors.redAccent),
            const SizedBox(width: 8),
            const Text(
              '0:01',
              style: TextStyle(color: Colors.white, fontSize: 15),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                cancelRecording ? 'اترك للإلغاء' : 'اسحب لليسار للإلغاء',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: cancelRecording ? Colors.redAccent : Colors.white70,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_left, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  Widget inputArea() {
    final hasText = messageController.text.trim().isNotEmpty;

    return Container(
      color: const Color(0xff0b141a),
      child: Column(
        children: [
          replyPreview(),
          recordingBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 6, 7, 8),
            child: Row(
              children: [
                GestureDetector(
                  onLongPressStart: (_) {
                    if (!hasText && editingIndex == null) startRecording();
                  },
                  onLongPressEnd: (_) {
                    if (!hasText && editingIndex == null) finishRecording();
                  },
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xff00a884),
                    child: IconButton(
                      onPressed: () {
                        if (editingIndex != null || hasText) {
                          sendText();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('اضغط مطولاً لتسجيل رسالة صوتية'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        editingIndex != null
                            ? Icons.check
                            : hasText
                                ? Icons.send
                                : Icons.mic,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xff202c33),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: showAttachmentSheet,
                          icon: const Icon(Icons.attach_file, color: Colors.white70),
                        ),
                        Expanded(
                          child: TextField(
                            controller: messageController,
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            minLines: 1,
                            maxLines: 4,
                            style: const TextStyle(color: Colors.white),
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'رسالة',
                              hintStyle: TextStyle(color: Colors.white54),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => sendText(),
                          ),
                        ),
                        const Icon(
                          Icons.emoji_emotions_outlined,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget normalAppBarTitle() {
    return Row(
      children: [
        CircleAvatar(radius: 20, backgroundImage: AssetImage(widget.imagePath)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.name,
                style: const TextStyle(color: Colors.white, fontSize: 17)),
            const Text('متصل الآن',
                style: TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
      ],
    );
  }

  PreferredSizeWidget chatAppBar() {
    if (selectedIndex != null) {
      final selected = messages[selectedIndex!];

      return AppBar(
        backgroundColor: const Color(0xff202c33),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () {
            setState(() {
              selectedIndex = null;
            });
          },
        ),
        title: const Text('1', style: TextStyle(color: Colors.white)),
        actions: [
          if (selected.isMe && selected.type == MessageType.text)
            IconButton(
              onPressed: startEditMessage,
              icon: const Icon(Icons.edit, color: Colors.white),
            ),
          IconButton(
            onPressed: deleteSelectedMessage,
            icon: const Icon(Icons.delete, color: Colors.white),
          ),
        ],
      );
    }

    return AppBar(
      backgroundColor: const Color(0xff202c33),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,
      title: normalAppBarTitle(),
      actions: const [
        Icon(Icons.videocam_outlined, color: Colors.white),
        SizedBox(width: 18),
        Icon(Icons.call_outlined, color: Colors.white),
        SizedBox(width: 18),
        Icon(Icons.more_vert, color: Colors.white),
        SizedBox(width: 8),
      ],
    );
  }

  Widget chatBackground() {
    return Container(
      color: const Color(0xff0b141a),
      child: CustomPaint(
        painter: WhatsAppBackgroundPainter(),
        child: Container(),
      ),
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xff0b141a),
        appBar: chatAppBar(),
        body: Stack(
          children: [
            chatBackground(),
            Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.only(top: 12, bottom: 12),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return messageBubble(index);
                    },
                  ),
                ),
                inputArea(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WhatsAppBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.025)
      ..strokeWidth = 1;

    for (double i = 0; i < size.width; i += 38) {
      for (double j = 0; j < size.height; j += 38) {
        canvas.drawCircle(Offset(i, j), 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class VoiceWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final heights = [8, 14, 20, 12, 18, 10, 22, 14, 8, 18, 12, 20];

    double x = 4;
    for (final h in heights) {
      final centerY = size.height / 2;
      canvas.drawLine(
        Offset(x, centerY - h / 2),
        Offset(x, centerY + h / 2),
        paint,
      );
      x += 9;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}