import 'dart:convert'; // JSON 데이터를 변환하기 위해 필요
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 로컬 파일(JSON)을 불러오기 위해 필요
import '../detail/detail_page.dart';

class QuestionPage extends StatefulWidget {
  final String question; // 이전 페이지에서 전달받은 질문 파일명

  // 생성자: 파일명을 필수 인자로 받음
  const QuestionPage({super.key, required this.question});

  @override
  State<StatefulWidget> createState() {
    return _QuestionPage();
  }
}

class _QuestionPage extends State<QuestionPage> {
  String title = ''; // 질문 제목을 저장할 변수
  int selectNumber = -1; // 사용자가 선택한 라디오 버튼의 인덱스 (-1은 미선택 상태)

  // JSON 파일을 로드하는 비동기 함수
  Future<String> loadAsset(String fileName) async {
    // assets 폴더 내의 json 파일을 읽어와서 문자열로 반환
    return await rootBundle.loadString('res/api/$fileName.json');
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title), // JSON에서 로드한 제목을 앱바에 표시
      ),
      body: FutureBuilder(
        // 비동기 데이터 로딩 (위젯 생성 시 JSON 로드 시작)
        future: loadAsset(widget.question),
        builder: (context, snapshot) {
          // 1. 데이터가 아직 도착하지 않았을 때 (로딩 중)
          if (snapshot.hasData == false) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. 에러가 발생했을 때
          else if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            );
          }
          // 3. 데이터가 정상적으로 도착했을 때
          else {
            // JSON 문자열을 Map 형태로 변환 (디코딩)
            Map<String, dynamic> questions = jsonDecode(snapshot.data!);

            // 제목 설정 (화면 갱신에 영향을 주지 않는 변수라 setState 안 써도 됨, 하지만 다음 프레임에 반영됨)
            title = questions['title'].toString();

            // 질문 선택지 리스트 생성
            List<Widget> widgets;
            widgets = List<Widget>.generate(
              (questions['selects'] as List<dynamic>).length,
                  (int index) => SizedBox(
                height: 100,
                child: Column(
                  children: [
                    // 텍스트
                    Text(questions['selects'][index]),

                    // 라디오버튼
                    Radio(
                      value: index,
                      groupValue: selectNumber, // 현재 그룹에서 선택된 값
                      onChanged: (value) {
                        // 사용자가 버튼을 눌렀을 때 실행
                        setState(() {
                          // 화면을 다시 그려서 선택된 상태를 UI에 반영
                          selectNumber = index;
                        });
                      },
                    ),
                  ],
                ),
              ),
            );

            return Column(
              children: [

                Text(questions['question'].toString()),

                // 선택지 리스트를 스크롤 가능하게 배치
                Expanded(
                  child: ListView.builder(
                    itemCount: widgets.length,
                    itemBuilder: (context, index) {
                      final item = widgets[index];
                      return item;
                    },
                  ),
                ),

                // 결과 보기 버튼
                selectNumber == -1
                    ? Container() // 아무것도 선택 안 했으면 빈 공간
                //     : ElevatedButton(
                //   onPressed: () {
                //     print('선택한 번호: $selectNumber');
                //   },
                //   child: const Text('성격 보기'),
                // ),
                    : ElevatedButton(
                  onPressed: () {
                    // [수정된 부분] 터미널 출력 대신 페이지 이동 로직 추가
                    Map<String, dynamic> questions = jsonDecode(snapshot.data!); // 데이터 재참조

                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (context) {
                        return DetailPage(
                          // 질문 텍스트와 선택한 번호에 맞는 답변 텍스트를 전달
                          question: questions['question'].toString(),
                          answer: questions['answer'][selectNumber].toString(),
                        );
                      }),
                    );
                  },
                  child: const Text('성격 보기'),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}