import 'package:flutter/material.dart';
import '../../core/theme.dart';

class AppModal extends StatelessWidget {
  final Widget child;
  final VoidCallback? onClose;
  final double width;

  const AppModal({required this.child, this.onClose, this.width = 360, super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: Container(
              color: Colors.black.withOpacity(0.8),
            ),
          ),
        ),
        Center(
          child: Container(
            width: width,
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              children: [
                if (onClose != null)
                  Positioned(
                    top: 14,
                    right: 16,
                    child: IconButton(
                      icon: Icon(Icons.close, color: AppColors.muted, size: 20),
                      onPressed: onClose,
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(top: onClose != null ? 8 : 0),
                  child: SingleChildScrollView(
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
