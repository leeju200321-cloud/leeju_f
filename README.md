# leeju_f (jin_f)

가족 4명(아빠, 엄마, 자녀 1, 자녀 2)의 사진을 구성원별·날짜별로 정리하는 Flutter 시작 프로젝트입니다.

## 포함된 기능
- Firebase 휴대폰 번호(SMS) 로그인 기본 흐름
- 가족 구성원 필터
- 갤러리 사진 선택 및 Firebase Storage 업로드
- Firestore에 사진 메타데이터 저장
- 핑크 파스텔 UI
- GitHub Actions: push 및 수동 실행, Android APK + unsigned iOS IPA 아티팩트

## 먼저 알아둘 점
이 ZIP은 **개발 시작용 프로젝트 소스**입니다. Firebase 프로젝트별 설정이 없으므로 그대로는 로그인/클라우드 기능을 실행할 수 없습니다. Firebase 설정과 보안 규칙을 완료해야 실제 가족 사진을 안전하게 저장할 수 있습니다. 현재 구현은 공용 전화번호 계정으로 로그인하는 기본 형태이며, 가족별 권한 초대/공유 정책은 추가 개발이 필요합니다.

## Firebase 설정
1. Firebase Console에서 프로젝트를 만듭니다.
2. Android 앱 패키지 ID를 `com.jin_f.jin_f`로 등록합니다. iOS도 사용할 경우 Bundle ID를 같은 값으로 등록합니다.
3. Authentication > Sign-in method에서 Phone을 활성화합니다.
4. Cloud Firestore와 Storage를 생성합니다.
5. 로컬 Flutter 환경에서 FlutterFire CLI를 설치하고 프로젝트 루트에서 실행합니다.
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
6. 생성된 `lib/firebase_options.dart`를 확인합니다. 이 파일의 전체 내용을 GitHub 저장소 Settings > Secrets and variables > Actions에 `FIREBASE_OPTIONS_DART` 이름으로 등록합니다.
   - 비밀값에는 Dart 파일 전체 내용을 넣습니다.
   - 실제 서비스에서는 Firebase 보안 규칙을 반드시 설정하세요.
7. GitHub에 코드를 push하면 Actions가 Android APK와 unsigned IPA를 빌드합니다. Actions 탭의 실행 결과에서 Artifacts를 내려받을 수 있습니다.

## Android / iOS 빌드
- Android: `flutter build apk --release`
- iOS unsigned: `flutter build ipa --release --no-codesign`
- unsigned IPA는 서명되지 않아 일반 iPhone에 바로 설치할 수 없습니다. 배포에는 Apple 개발자 계정과 서명 절차가 필요합니다.

## 권한
- Android: 인터넷, 카메라 권한 선언. 갤러리는 image_picker/Android Photo Picker 흐름을 사용합니다.
- iOS: 카메라 및 사진 보관함 사용 설명 문구 포함.

## 보안 및 출시 전 점검
- Firestore/Storage 보안 규칙에서 로그인 사용자와 가족 데이터 접근 범위를 제한하세요.
- SMS 인증은 Firebase 요금·쿼터·국가별 제한이 적용될 수 있습니다.
- 공용 계정은 가족 모두가 동일 계정을 쓰므로 누가 사진을 올렸는지 구분하기 어렵습니다.
- 사진 삭제, 즐겨찾기, 날짜별 검색, 카메라 촬영 UI, 가족별 초대/권한은 다음 개발 단계에서 추가할 수 있습니다.
