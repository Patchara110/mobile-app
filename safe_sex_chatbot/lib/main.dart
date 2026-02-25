import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; //
import 'screens/chat_screen.dart'; //

void main() {
  runApp(const SafeSexChatApp());
}

class SafeSexChatApp extends StatelessWidget {
  const SafeSexChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Safe Sex Chatbot',
      
      // --- การตกแต่งฟอนต์และธีมสว่าง (Light Mode) ---
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        // ใช้ฟอนต์ Kanit ทั้งแอปเพื่อให้ดูทันสมัยและเป็นมิตร
        textTheme: GoogleFonts.kanitTextTheme(
          ThemeData.light().textTheme,
        ),
      ),

      // --- การตกแต่งธีมมืด (Dark Mode) ---
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.kanitTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),

      // ตั้งค่าให้เปลี่ยนโหมดตามการตั้งค่าของตัวเครื่อง
      themeMode: ThemeMode.system, 

      home: ChatScreen(), 
    );
  }
}