import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/chat_screen.dart'; // ตรวจสอบว่ามีโฟลเดอร์ screens และไฟล์ chat_screen.dart อยู่จริง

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
      
      // --- การตกแต่งธีมสีเขียว-ขาว และฟอนต์ Kanit ---
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        // ใช้ฟอนต์ Kanit ทั้งแอปเพื่อให้ดูทันสมัยตามที่คุณต้องการ
        textTheme: GoogleFonts.kanitTextTheme(
          ThemeData.light().textTheme,
        ),
      ),

      // รองรับ Dark Mode อัตโนมัติ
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

      themeMode: ThemeMode.system, 

      // --- เปลี่ยนจากหน้าตัวเลข เป็นหน้า ChatScreen ---
      home: ChatScreen(), 
    );
  }
}