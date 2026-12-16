import 'package:flutter/material.dart';

void showVideoNotice(BuildContext context, String title) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(
          '$title\nMàn này chưa có video. Con chọn màn có nút chơi nhé!',
        ),
        showCloseIcon: true,
      ),
    );
}
