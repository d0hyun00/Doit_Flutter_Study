import 'package:flutter/material.dart';

class DetailPage extends StatefulWidget {
  final String question; // 전달받은 질문
  final String answer;   // 전달받은 답변

  const DetailPage({super.key, required this.answer, required this.question});

  @override
  State<StatefulWidget> createState() {
    return _DetailPage();
  }
}

class _DetailPage extends State<DetailPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(widget.question), // 위젯에 전달된 질문 표시
            Text(widget.answer), // 위젯에 전달된 답변 표시
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // 이전 화면으로 돌아가기
              },
              child: const Text('돌아가기'),
            ),
          ],
        ),
      ),
    );
  }
}