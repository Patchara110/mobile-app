import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart'; // อย่าลืมเพิ่มใน pubspec.yaml และ import
import '../models/chat_message.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  // 1. รายการคำถามตัวอย่าง
  final List<String> _suggestions = [
    "ถุงยางแตกทำยังไง?",
    "ยาคุมฉุกเฉินกินตอนไหน?",
    "ตรวจ HIV ฟรีที่ไหน?",
    "วิธีใส่ถุงยางที่ถูกต้อง"
  ];

  // ฟังก์ชันสำหรับโทรสายด่วน 1663
  Future<void> _makeCall() async {
    final Uri url = Uri.parse('tel:1663');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _handleSend([String? text]) async {
    String messageText = text ?? _controller.text;
    if (messageText.isEmpty) return;

    String time = DateFormat('HH:mm').format(DateTime.now());

    setState(() {
      _messages.add({"role": MessageRole.user, "content": messageText, "time": time});
      _isLoading = true;
    });
    _controller.clear();

    try {
      String reply = await _apiService.sendChatMessage(messageText);
      setState(() {
        _messages.add({
          "role": MessageRole.assistant,
          "content": reply,
          "time": DateFormat('HH:mm').format(DateTime.now()),
        });
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : const Color(0xFFF7F9FB),
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        elevation: 1,
        title: _buildAppBarTitle(isDarkMode),
        actions: [
          // 2. ปุ่มสายด่วน 1663
          IconButton(
            icon: const Icon(Icons.phone_in_talk, color: Colors.redAccent),
            onPressed: _makeCall,
            tooltip: 'สายด่วน 1663',
          ),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildChatBubble(msg['content'], msg['role'] == MessageRole.user, msg['time'], isDarkMode);
              },
            ),
          ),
          // 3. เมนูคำถามแนะนำ (จะแสดงเมื่อยังไม่มีการคุย หรือแสดงค้างไว้ก็ได้)
          if (!_isLoading) _buildSuggestionBar(isDarkMode),
          
          if (_isLoading) const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("กำลังพิมพ์...", style: TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          _buildInputArea(isDarkMode),
        ],
      ),
    );
  }

  // ส่วนหัวแอปแบบแชท
  Widget _buildAppBarTitle(bool isDarkMode) {
    return Row(
      children: [
        const CircleAvatar(backgroundColor: Color(0xFFC8E6C9), child: Icon(Icons.support_agent, color: Colors.green)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Safe Sex", style: GoogleFonts.kanit(fontSize: 16, fontWeight: FontWeight.w500, color: isDarkMode ? Colors.white : Colors.black87)),
            Row(children: [
              const Icon(Icons.circle, color: Colors.green, size: 8),
              const SizedBox(width: 4),
              Text("พร้อมให้บริการ", style: GoogleFonts.kanit(fontSize: 10, color: Colors.green)),
            ]),
          ],
        ),
      ],
    );
  }

  // แถบคำถามแนะนำ
  Widget _buildSuggestionBar(bool isDarkMode) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _suggestions.map((text) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: ActionChip(
            label: Text(text, style: GoogleFonts.kanit(fontSize: 12)),
            onPressed: () => _handleSend(text),
            backgroundColor: isDarkMode ? Colors.grey[800] : const Color(0xFFE8F5E9),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        )).toList(),
      ),
    );
  }

  // ฟองแชท
  Widget _buildChatBubble(String text, bool isUser, String time, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            decoration: BoxDecoration(
              color: isUser ? const Color(0xFF81C784) : (isDarkMode ? Colors.grey[800] : Colors.white),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2))],
            ),
            child: Text(text, style: GoogleFonts.kanit(color: isUser ? Colors.white : (isDarkMode ? Colors.white : Colors.black87), fontSize: 14)),
          ),
          const SizedBox(height: 2),
          Text(time, style: GoogleFonts.kanit(fontSize: 9, color: Colors.grey)),
        ],
      ),
    );
  }

  // ช่องกรอกข้อความ
  Widget _buildInputArea(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: isDarkMode ? Colors.grey[900] : Colors.white),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                style: GoogleFonts.kanit(),
                decoration: InputDecoration(
                  hintText: "พิมพ์ข้อความ...",
                  filled: true,
                  fillColor: isDarkMode ? Colors.black : const Color(0xFFF1F1F1),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.send, color: Colors.white, size: 18)),
              onPressed: () => _handleSend(),
            ),
          ],
        ),
      ),
    );
  }
}