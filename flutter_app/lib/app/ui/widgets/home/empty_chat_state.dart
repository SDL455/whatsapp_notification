// import 'package:flutter/material.dart';
// import '../../../core/constants/app_text_styles.dart';
// import '../common/custom_button.dart';

// /// Widget ສຳລັບສະແດງເມື່ອບໍ່ມີ Chat
// class EmptyChatState extends StatelessWidget {
//   final VoidCallback onStartChat;

//   const EmptyChatState({
//     super.key,
//     required this.onStartChat,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.chat_bubble_outline,
//             size: 80,
//             color: Colors.grey.shade400,
//           ),
//           const SizedBox(height: 16),
//           Text(
//             'ຍັງບໍ່ມີການສົນທະນາ',
//             style: AppTextStyles.bodyLarge.copyWith(
//               color: Colors.grey.shade600,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'ກົດປຸ່ມ + ເພື່ອເລີ່ມແຊັດໃໝ່',
//             style: AppTextStyles.bodySmall.copyWith(
//               color: Colors.grey.shade600,
//             ),
//           ),
//           const SizedBox(height: 24),
//           CustomButton(
//             text: 'ເລີ່ມແຊັດໃໝ່',
//             icon: Icons.add,
//             onPressed: onStartChat,
//             width: 200,
//           ),
//         ],
//       ),
//     );
//   }
// }
