import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart'; 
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

  final List<String> _suggestions = [
    "ถุงยางแตกทำยังไง?",
    "ยาคุมฉุกเฉินกินตอนไหน?",
    "ตรวจ HIV ฟรีที่ไหน?",
    "วิธีใส่ถุงยางที่ถูกต้อง"
  ];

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
        toolbarHeight: 75,
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        elevation: 1,
        title: _buildHeader(isDarkMode),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone_in_talk, color: Colors.redAccent),
            onPressed: _makeCall,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildBubble(msg['content'], msg['role'] == MessageRole.user, msg['time'], isDarkMode);
              },
            ),
          ),
          if (_messages.isEmpty) _buildSuggestionChips(isDarkMode),
          if (_isLoading) const LinearProgressIndicator(color: Colors.green, minHeight: 2),
          _buildInput(isDarkMode),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDarkMode) {
    return Row(
      children: [
        const CircleAvatar(backgroundColor: Color(0xFFC8E6C9), child: Icon(Icons.health_and_safety, color: Colors.green)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("พี่หมอให้คำปรึกษา", style: GoogleFonts.kanit(fontSize: 17, fontWeight: FontWeight.w500, color: isDarkMode ? Colors.white : Colors.black87)),
            Text("พร้อมให้บริการออนไลน์", style: GoogleFonts.kanit(fontSize: 11, color: Colors.green)),
          ],
        ),
      ],
    );
  }

  Widget _buildSuggestionChips(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _suggestions.map((s) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: ActionChip(
            label: Text(s, style: GoogleFonts.kanit(fontSize: 12)),
            onPressed: () => _handleSend(s),
            backgroundColor: isDarkMode ? Colors.grey[800] : Colors.green[50],
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildBubble(String text, bool isUser, String time, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
            decoration: BoxDecoration(
              color: isUser ? const Color(0xFF81C784) : (isDarkMode ? Colors.grey[800] : Colors.white),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 2)],
            ),
            child: Text(text, style: GoogleFonts.kanit(color: isUser ? Colors.white : (isDarkMode ? Colors.white : Colors.black87))),
          ),
          Text(time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildInput(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: isDarkMode ? Colors.grey[900] : Colors.white,
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: "พิมพ์ข้อความที่นี่...",
                  filled: true,
                  fillColor: isDarkMode ? Colors.black : Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: Colors.green,
              child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: () => _handleSend()),
            ),
          ],
        ),
      ),
    );
  }
}