import 'package:flutter/material.dart';

class ChatSummaryWidget extends StatelessWidget {
  const ChatSummaryWidget({
    super.key,
    required this.name,
    required this.lastMessage,
    required this.imagePath,
    required this.time,
    required this.mssgCount,
    required this.onTap,
  });

  final String name;
  final String imagePath;
  final String time;
  final String lastMessage;
  final int mssgCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.white10,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            CircleAvatar(
              foregroundImage: AssetImage(imagePath),
              radius: 28,
              backgroundColor: Colors.white,
              child: const Icon(Icons.person, color: Colors.black),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        time,
                        style: const TextStyle(
                          color: Color(0xff00a884),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      Expanded(
                        child: Text(
                          lastMessage,
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (mssgCount > 0)
                        CircleAvatar(
                          radius: 10,
                          backgroundColor: const Color(0xff00a884),
                          child: Text(
                            '$mssgCount',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}