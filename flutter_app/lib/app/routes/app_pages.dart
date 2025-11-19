import 'package:get/get.dart';
import '../ui/pages/welcome_page.dart';
import '../ui/pages/register_page.dart';
import '../ui/pages/login_page.dart';
import '../ui/pages/profile_page.dart';
import '../ui/pages/home_page.dart';
import '../ui/pages/chat_page.dart';

class AppPages {
  static final routes = <GetPage>[
    GetPage(name: '/welcome', page: () => const WelcomePage()),
    GetPage(name: '/register', page: () => const RegisterPage()),
    GetPage(name: '/login', page: () => const LoginPage()),
    GetPage(name: '/profile', page: () => const ProfilePage()),
    GetPage(name: '/home', page: () => const HomePage()),
    GetPage(name: '/chat', page: () => const ChatPage()),
  ];
}
