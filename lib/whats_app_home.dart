import 'package:flutter/material.dart';
import 'package:whats_app_clone/chat_data.dart';
import 'package:whats_app_clone/chat_screen.dart';
import 'package:whats_app_clone/chat_summary_widget.dart';
import 'package:whats_app_clone/custom_search_widget.dart';

class WhatsAppHome extends StatefulWidget {
  const WhatsAppHome({super.key});

  @override
  State<WhatsAppHome> createState() => _WhatsAppHomeState();
}

class _WhatsAppHomeState extends State<WhatsAppHome> {
  final List<Map<String, dynamic>> chatList = [
    {
      "name": "Ali",
      "lastMssg": "تمام، أرسل لي الملف",
      "time": "5:01 م",
      "imagePath": "assets/images/image_1.jpg",
      "count": 2,
    },
    {
      "name": "Ahmed",
      "lastMssg": "وين وصلت في المشروع؟",
      "time": "4:42 م",
      "imagePath": "assets/images/image_2.jpg",
      "count": 1,
    },
    {
      "name": "Sara",
      "lastMssg": "الصورة وصلت",
      "time": "3:20 م",
      "imagePath": "assets/images/image_3.jpg",
      "count": 0,
    },
    {
      "name": "Mohammed",
      "lastMssg": "باقي نعدل شاشة الدردشة",
      "time": "2:15 م",
      "imagePath": "assets/images/image_4.jpg",
      "count": 4,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WhatsApp Clone',
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xff0b141a),
          appBar: AppBar(
            backgroundColor: const Color(0xff0b141a),
            elevation: 0,
            title: const Text(
              "واتساب",
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: const [
              Icon(Icons.camera_alt_outlined, color: Colors.white),
              SizedBox(width: 18),
              Icon(Icons.search, color: Colors.white),
              SizedBox(width: 18),
              Icon(Icons.more_vert, color: Colors.white),
              SizedBox(width: 8),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(78),
              child: CustomSearchWidget(),
            ),
          ),
          body: ListView.separated(
            itemCount: chatList.length,
            separatorBuilder: (context, index) {
              return const Divider(
                height: 1,
                thickness: 0.3,
                color: Color(0xff202c33),
                indent: 78,
              );
            },
            itemBuilder: (context, index) {
              final chat = chatList[index];

              return ChatSummaryWidget(
                name: chat["name"],
                lastMessage: ChatData.getLastMessage(chat["name"]),
                time: ChatData.getLastTime(chat["name"]),
                imagePath: chat["imagePath"],
                mssgCount: chat["count"],
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        name: chat["name"],
                        imagePath: chat["imagePath"],
                      ),
                    ),
                  );

                  setState(() {});
                },
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: const Color(0xff00a884),
            onPressed: () {},
            child: const Icon(Icons.chat, color: Colors.black),
          ),
        ),
      ),
    );
  }
}