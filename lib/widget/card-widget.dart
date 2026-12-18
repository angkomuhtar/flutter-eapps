import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/constants/app_colors.dart';

class CardWidget extends StatelessWidget {
  final Widget? header;
  final Widget content;
  final Widget? footer;

  const CardWidget({this.header, required this.content, this.footer});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: .1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          if (header != null) ...[
            Container(
              padding: EdgeInsets.only(bottom: 12),
              margin: EdgeInsets.only(bottom: 16),
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.grey)),
              ),
              child: header,
            ),
          ],
          content,
          if (footer != null)
            Container(padding: EdgeInsets.only(top: 24), child: footer),
        ],
      ),
    );
  }
}
