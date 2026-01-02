// import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // rootBundle 사용을 위해 필요
import 'dart:convert'; // jsonDecode 사용을 위해 필요
import '../sub/question_page.dart';


/// 메인 화면 위젯
/// StatefulWidget: 화면 상태가 바뀔 수 있는 위젯
class MainPage extends StatefulWidget {

  //const를 사용하여 성능 최적화
  const MainPage({super.key});

  // StatefulWidget은 반드시 State 객체를 반환.
  @override
  State<StatefulWidget> createState() {
    return _MainPage();
  }
}
/// MainPage의 상태(State)를 관리하는 클래스
class _MainPage extends State<MainPage> {

  /// 1️⃣ assets에 있는 JSON 파일을 비동기로 읽어오는 함수
  /// - Future<String>: 나중에 String 값을 돌려준다는 의미
  /// - async / await: 파일 로딩이 끝날 때까지 기다림
  Future<String> loadAsset() async {
    // res/api/list.json 파일의 내용을 문자열로 읽어 반환
    return await rootBundle.loadString('res/api/list.json');
  }

  /// 화면을 그리는 함수
  /// Flutter 위젯은 build()에서 UI를 구성함
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 복잡한 조건문 없이 이 코드만 남기세요
        appBar: AppBar(
          title: const Text('심리 테스트 목록'),
        ),
    // return Scaffold(
      // appBar: AppBar(
      //
      //   title: Text(
      //     bannerUse
      //         ? remoteConfig.getString('welcome') // bannerUse가 true일 때
      //         : '심리 테스트 목록',                 // bannerUse가 false일 때
      //   ),
      // ),


      // 화면 본문
      body: FutureBuilder<String>(
        // loadAsset() 실행 결과(Future)를 FutureBuilder에 전달
        future: loadAsset(),

        // future의 상태에 따라 UI를 다르게 그림
        builder: (context, snapshot) {

          // 비동기 작업의 현재 상태에 따라 분기
          switch (snapshot.connectionState) {

          // 2️⃣ 아직 데이터를 가져오는 중일 때
            case ConnectionState.waiting:
              return const Center(
                child: CircularProgressIndicator(), // 로딩 아이콘
              );

          // 3️⃣ 데이터 로딩이 끝났을 때
            case ConnectionState.done:

            // 데이터가 정상적으로 존재하면
              if (snapshot.hasData) {

                // JSON 문자열을 Map<String, dynamic> 형태로 변환
                Map<String, dynamic> list = jsonDecode(snapshot.data!);

                // ListView.builder: 스크롤 가능한 리스트 생성
                return ListView.builder(
                  // 리스트의 전체 아이템 개수
                  itemCount: list['count'],

                  // 각 아이템을 어떻게 그릴지 정의
                  itemBuilder: (context, index) {

                    return InkWell(
                      // 아이템 클릭 시 실행되는 함수
                      onTap: () {
                        // print(
                        //     "${list['questions'][index]['title']} 클릭됨"
                        // );
                        Navigator.of(context).push(MaterialPageRoute(builder: (context){
                          return QuestionPage(question: list['questions'][index]['file'].toString());
                        }));

                      },

                      // 각 카드의 높이 지정
                      child: SizedBox(
                        height: 80,

                        // 카드 형태의 UI
                        child: Card(
                          child: Center(
                            child: Text(
                              // JSON에서 title 값을 꺼내서 표시
                              list['questions'][index]['title'].toString(),
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );

              } else if (snapshot.hasError) {
                return const Center(
                  child: Text('데이터를 불러올 수 없습니다.'),
                );
              }

              return const Center(
                child: Text('데이터가 없습니다.'),
              );

            default:
              return const Center(
                child: Text('준비 중...'),
              );
          }
        },
      ),
    );
  }
}