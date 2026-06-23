// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get login => '로그인';

  @override
  String get signup => '회원가입';

  @override
  String get password => '비밀번호';

  @override
  String get passwordConfirm => '비밀번호 확인';

  @override
  String get email => '이메일';

  @override
  String get studentId => '학번';

  @override
  String get studentIdEmpty => '학번을 입력해주세요.';

  @override
  String get realName => '실명';

  @override
  String get name => '이름';

  @override
  String get nameEmpty => '이름을 입력해 주세요.';

  @override
  String get emailInvalidDomainError => '@ksa.hs.kr 이메일을 입력해주세요.';

  @override
  String get passwordEmpty => '비밀번호를 입력해주세요.';

  @override
  String get passwordLengthError => '비밀번호는 6자리 이상이어야 합니다.';

  @override
  String get passwordNotMatch => '비밀번호가 일치하지 않습니다.';

  @override
  String get loginError => '사용자이름 또는 비밀번호가 일치하지 않습니다.';

  @override
  String get verificationNeeded =>
      '이메일 인증이 완료되지 않았습니다.\n메일함을 확인하거나 인증 버튼을 눌러주세요.';

  @override
  String get resendVerification => '인증 메일 다시 보내기';

  @override
  String get accountAlreadyExists => '이미 가입한 사용자입니다.';

  @override
  String get hasAccount => '이미 계정이 있으신가요?';

  @override
  String get noAccount => '아직 계정이 없으신가요?';

  @override
  String get confirm => '확인';

  @override
  String get signupVerificationMailSent => '인증 메일 발송';

  @override
  String signupVerificationMailText(Object email) {
    return '$email 주소로 인증 링크를 보냈습니다.\n메일함 확인 후 링크를 클릭하면 가입이 완료됩니다.';
  }

  @override
  String get unkown => '(알 수 없음)';

  @override
  String get logout => '로그아웃';

  @override
  String get search => '검색';

  @override
  String get home => '홈';

  @override
  String get profile => '프로필';

  @override
  String get settings => '설정';

  @override
  String welcomeUser(Object nickname) {
    return '$nickname님';
  }

  @override
  String get infoCreatedAt => '가입 시각';

  @override
  String get infoUpdatedAt => '수정 시각';

  @override
  String get editProfile => '내 정보 수정하기';

  @override
  String get changePassword => '비밀번호 변경하기';

  @override
  String get cannotLoad => '불러올 수 없음';

  @override
  String get lang => '언어';

  @override
  String get appInfo => '앱 정보';

  @override
  String get tabLostTitle => '잃어버린 분실물';

  @override
  String get tabFoundTitle => '습득한 분실물';

  @override
  String get locationInfo => '위치 정보';

  @override
  String get selectBuilding => '건물 선택';

  @override
  String get hintBuilding => '건물을 선택하세요';

  @override
  String get selectFloor => '층 선택';

  @override
  String get hintFloor => '몇 층인가요?';

  @override
  String get touchPin => '위치를 터치하여 핀을 고정하세요';

  @override
  String get detailLocation => '위치 세부 정보 (선택)';

  @override
  String get errorBuilding => '건물을 선택해 주세요.';

  @override
  String get errorFloor => '층수를 선택해주세요.';

  @override
  String get building_main => '본관';

  @override
  String get building_tam => '탐구관';

  @override
  String get building_hyeong => '형설관';

  @override
  String get building_chang => '창조관';

  @override
  String get building_ye => '예지관';

  @override
  String get building_gyeon => '견우관';

  @override
  String get building_jig => '직녀관';

  @override
  String get building_other => '기타';

  @override
  String get floor_etc => '기타';

  @override
  String get photoTitle => '사진';

  @override
  String photoMaxError(Object max) {
    return '사진은 최대 $max장까지만 업로드 가능합니다.';
  }

  @override
  String get photoPermissionError => '카메라 접근 권한이 없습니다.';

  @override
  String get photoNoSelection => '선택된 사진이 없습니다.';

  @override
  String get photoSourceCamera => '촬영';

  @override
  String get photoSourceGallery => '갤러리';

  @override
  String get finalConfirmTitle => '등록하기';

  @override
  String get finalConfirmLabelTitle => '제목';

  @override
  String get finalConfirmLabelLocation => '위치';

  @override
  String get finalConfirmLabelPhoto => '사진';

  @override
  String finalConfirmPhotoCount(Object count) {
    return '$count장';
  }

  @override
  String get finalConfirmSubmit => '등록하기';

  @override
  String get finalConfirmSuccess => '등록되었습니다.';

  @override
  String get finalConfirmErrorInterpret => '서버 응답을 해석할 수 없습니다.';

  @override
  String get infoTitle => '기본 정보';

  @override
  String get infoLabelTitle => '제목';

  @override
  String get infoHintTitle => '제목을 입력하세요';

  @override
  String get infoErrorTitle => '제목을 입력해주세요.';

  @override
  String get infoLabelContent => '설명';

  @override
  String get infoHintContent => '내용을 설명해 주세요';

  @override
  String get infoErrorContent => '설명을 입력해주세요.';

  @override
  String get registerFound => '습득한 분실물 등록';

  @override
  String get version => '버전';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get termsOfService => '이용약관';

  @override
  String get licenses => '라이선스';

  @override
  String get agreeTermsOfService => '이용약관에 동의합니다.';

  @override
  String get agreePrivacyPolicy => '개인정보 처리방침에 동의합니다.';

  @override
  String get viewDetails => '내용확인';

  @override
  String get ageConfirmation => '만 14세 이상입니다.';

  @override
  String locationFormat(Object building, Object floor) {
    return '$building $floor';
  }

  @override
  String get noFounditems => '등록된 분실물이 없습니다.';

  @override
  String get passwordChangedSuccessfully => '비밀번호가 성공적으로 변경되었습니다.';

  @override
  String get currentPassword => '현재 비밀번호';

  @override
  String get newPassword => '새 비밀번호';

  @override
  String get confirmNewPassword => '새 비밀번호 확인';

  @override
  String get changePasswordError => '기존 비밀번호가 틀렸습니다.';

  @override
  String get account => '계정';

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get deleteAccountSuccess => '계정이 성공적으로 삭제되었습니다.';

  @override
  String get deleteAccountWarning => '정말로 계정을 삭제하시겠습니까?\n이 작업은 되돌릴 수 없습니다.';

  @override
  String get cancel => '취소';

  @override
  String get hideResolved => '해결된 글 숨기기';

  @override
  String get sort => '정렬';

  @override
  String get sortLatest => '최신순';

  @override
  String get sortOldest => '오래된순';

  @override
  String get sortAccuracy => '정확도순';

  @override
  String get filter => '필터';

  @override
  String get filterBuilding => '건물별';

  @override
  String get filterFloor => '층별';

  @override
  String get filterApplied => '필터 적용됨';

  @override
  String get resolved => '해결됨';

  @override
  String get markResolved => '해결됨으로 표시';

  @override
  String get publishLost => '잃어버린 분실물 게시하기';

  @override
  String get expectedLocation => '예상 위치';

  @override
  String get iDontKnow => '모르겠음';

  @override
  String get enterResendEmail => '회원가입 시 입력했던 이메일을 확인해주세요.';

  @override
  String get notification => '알림';

  @override
  String get noNotifications => '새로운 알림이 없습니다.';

  @override
  String get notificationReportTitle => '새로운 제보';

  @override
  String notificationReportIntro(Object author) {
    return '$author로 부터 온 사용자님의 잃어버린 분실물에 대한 제보';
  }

  @override
  String get notificationReportViewOriginal => '원본 게시글 보기';

  @override
  String notificationReportMessage(Object building) {
    return '$building 근처에서 물건을 찾았다는 제보가 있어요.';
  }

  @override
  String get display => '디스플레이';

  @override
  String get theme => '테마';

  @override
  String get lightMode => '라이트모드';

  @override
  String get darkMode => '다크모드';

  @override
  String get systemMode => '시스템 설정';

  @override
  String get matchingTime => '매칭 일시';

  @override
  String get foundSimilarItem => '비슷한 분실물을 발견했어요!';

  @override
  String get similarItemDetected => '회원님이 등록하신 분실물과 유사한 습득물이 포착되었습니다.';

  @override
  String get checkMyLost => '내 분실물 확인';

  @override
  String get viewFoundItem => '발견된 습득물 보기';

  @override
  String get author => '작성자';

  @override
  String get newMatching => '새로운 매칭';

  @override
  String get newReport => '새로운 리포트';

  @override
  String get description => '상세 내용';

  @override
  String get reportSimilarItem => '비슷한 물건 제보하기';

  @override
  String get searching => '찾는 중';

  @override
  String get estimatedLocation => '예상 위치';

  @override
  String get location => '위치';

  @override
  String signupTermsAgreement(String terms, String privacy) {
    return '회원가입을 할 경우, Pingo의 $terms에 동의하고 $privacy을 확인한 것으로 간주됩니다.';
  }

  @override
  String get deletePost => '게시물 삭제';

  @override
  String get deleteConfirmMessage => '정말로 이 게시물을 삭제하시겠습니까?';

  @override
  String get delete => '삭제';

  @override
  String get postDeleted => '게시물이 성공적으로 삭제되었습니다.';
}
