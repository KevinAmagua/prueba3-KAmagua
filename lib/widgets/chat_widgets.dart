import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class ChatRoleAvatar extends StatelessWidget {
  const ChatRoleAvatar({super.key, required this.role, this.radius = 18});

  final String role;
  final double radius;

  bool get _isClimber => role == 'andinista';

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: _isClimber ? AppColors.teal : AppColors.amberLight,
      foregroundColor: AppColors.navy,
      child: Icon(
        _isClimber ? Icons.hiking : Icons.health_and_safety,
        size: radius,
      ),
    );
  }
}

class ChatHeader extends StatelessWidget {
  const ChatHeader({super.key, required this.title, required this.role});

  final String title;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ChatRoleAvatar(role: role, radius: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const Text(
                'Mensajes en tiempo real',
                style: TextStyle(fontSize: 12, color: AppColors.navySoft),
              ),
            ],
          ),
        ),
        const Icon(Icons.forum_outlined, color: AppColors.teal),
      ],
    );
  }
}

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.sender,
    required this.message,
    required this.currentRole,
  });

  final String sender;
  final String message;
  final String currentRole;

  @override
  Widget build(BuildContext context) {
    if (sender == 'sistema') {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.amberLight.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.amber.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, size: 18, color: AppColors.amber),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 13, color: AppColors.navy),
              ),
            ),
          ],
        ),
      );
    }

    final isMe = sender == currentRole;
    final isClimber = sender == 'andinista';
    final name = isClimber ? 'Andinista' : 'Rescatista';
    final bubbleColor = isMe
        ? (isClimber ? AppColors.teal : AppColors.navyMid)
        : Colors.white;
    final textColor = isMe && !isClimber ? Colors.white : AppColors.navy;

    final bubble = Flexible(
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              isMe ? 'Tú' : name,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.navySoft,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(15),
                topRight: const Radius.circular(15),
                bottomLeft: Radius.circular(isMe ? 15 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 15),
              ),
              border: Border.all(
                color: isMe ? Colors.transparent : AppColors.tealSoft,
              ),
            ),
            child: Text(
              message,
              style: TextStyle(fontSize: 14, color: textColor),
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: isMe
            ? [
                bubble,
                const SizedBox(width: 8),
                ChatRoleAvatar(role: sender, radius: 15),
              ]
            : [
                ChatRoleAvatar(role: sender, radius: 15),
                const SizedBox(width: 8),
                bubble,
              ],
      ),
    );
  }
}
