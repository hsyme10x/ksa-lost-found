import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// No description provided for @login.
  ///
  /// In ko, this message translates to:
  /// **'로그인'**
  String get login;

  /// No description provided for @signup.
  ///
  /// In ko, this message translates to:
  /// **'회원가입'**
  String get signup;

  /// No description provided for @password.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호'**
  String get password;

  /// No description provided for @passwordConfirm.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 확인'**
  String get passwordConfirm;

  /// No description provided for @email.
  ///
  /// In ko, this message translates to:
  /// **'이메일'**
  String get email;

  /// No description provided for @studentId.
  ///
  /// In ko, this message translates to:
  /// **'학번'**
  String get studentId;

  /// No description provided for @studentIdEmpty.
  ///
  /// In ko, this message translates to:
  /// **'학번을 입력해주세요.'**
  String get studentIdEmpty;

  /// No description provided for @realName.
  ///
  /// In ko, this message translates to:
  /// **'실명'**
  String get realName;

  /// No description provided for @name.
  ///
  /// In ko, this message translates to:
  /// **'이름'**
  String get name;

  /// No description provided for @nameEmpty.
  ///
  /// In ko, this message translates to:
  /// **'이름을 입력해 주세요.'**
  String get nameEmpty;

  /// No description provided for @emailInvalidDomainError.
  ///
  /// In ko, this message translates to:
  /// **'@ksa.hs.kr 이메일을 입력해주세요.'**
  String get emailInvalidDomainError;

  /// No description provided for @passwordEmpty.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 입력해주세요.'**
  String get passwordEmpty;

  /// No description provided for @passwordLengthError.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호는 6자리 이상이어야 합니다.'**
  String get passwordLengthError;

  /// No description provided for @passwordNotMatch.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 일치하지 않습니다.'**
  String get passwordNotMatch;

  /// No description provided for @loginError.
  ///
  /// In ko, this message translates to:
  /// **'사용자이름 또는 비밀번호가 일치하지 않습니다.'**
  String get loginError;

  /// No description provided for @verificationNeeded.
  ///
  /// In ko, this message translates to:
  /// **'이메일 인증이 완료되지 않았습니다.\n메일함을 확인하거나 인증 버튼을 눌러주세요.'**
  String get verificationNeeded;

  /// No description provided for @resendVerification.
  ///
  /// In ko, this message translates to:
  /// **'인증 메일 다시 보내기'**
  String get resendVerification;

  /// No description provided for @accountAlreadyExists.
  ///
  /// In ko, this message translates to:
  /// **'이미 가입한 사용자입니다.'**
  String get accountAlreadyExists;

  /// No description provided for @hasAccount.
  ///
  /// In ko, this message translates to:
  /// **'이미 계정이 있으신가요?'**
  String get hasAccount;

  /// No description provided for @noAccount.
  ///
  /// In ko, this message translates to:
  /// **'아직 계정이 없으신가요?'**
  String get noAccount;

  /// No description provided for @confirm.
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get confirm;

  /// No description provided for @signupVerificationMailSent.
  ///
  /// In ko, this message translates to:
  /// **'인증 메일 발송'**
  String get signupVerificationMailSent;

  /// No description provided for @signupVerificationMailText.
  ///
  /// In ko, this message translates to:
  /// **'{email} 주소로 인증 링크를 보냈습니다.\n메일함 확인 후 링크를 클릭하면 가입이 완료됩니다.'**
  String signupVerificationMailText(Object email);

  /// No description provided for @unkown.
  ///
  /// In ko, this message translates to:
  /// **'(알 수 없음)'**
  String get unkown;

  /// No description provided for @logout.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get logout;

  /// No description provided for @search.
  ///
  /// In ko, this message translates to:
  /// **'검색'**
  String get search;

  /// No description provided for @home.
  ///
  /// In ko, this message translates to:
  /// **'홈'**
  String get home;

  /// No description provided for @profile.
  ///
  /// In ko, this message translates to:
  /// **'프로필'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settings;

  /// No description provided for @welcomeUser.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님'**
  String welcomeUser(Object nickname);

  /// No description provided for @infoCreatedAt.
  ///
  /// In ko, this message translates to:
  /// **'가입 시각'**
  String get infoCreatedAt;

  /// No description provided for @infoUpdatedAt.
  ///
  /// In ko, this message translates to:
  /// **'수정 시각'**
  String get infoUpdatedAt;

  /// No description provided for @editProfile.
  ///
  /// In ko, this message translates to:
  /// **'내 정보 수정하기'**
  String get editProfile;

  /// No description provided for @changePassword.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 변경하기'**
  String get changePassword;

  /// No description provided for @cannotLoad.
  ///
  /// In ko, this message translates to:
  /// **'불러올 수 없음'**
  String get cannotLoad;

  /// No description provided for @lang.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get lang;

  /// No description provided for @appInfo.
  ///
  /// In ko, this message translates to:
  /// **'앱 정보'**
  String get appInfo;

  /// No description provided for @tabLostTitle.
  ///
  /// In ko, this message translates to:
  /// **'잃어버린 분실물'**
  String get tabLostTitle;

  /// No description provided for @tabFoundTitle.
  ///
  /// In ko, this message translates to:
  /// **'습득한 분실물'**
  String get tabFoundTitle;

  /// No description provided for @locationInfo.
  ///
  /// In ko, this message translates to:
  /// **'위치 정보'**
  String get locationInfo;

  /// No description provided for @selectBuilding.
  ///
  /// In ko, this message translates to:
  /// **'건물 선택'**
  String get selectBuilding;

  /// No description provided for @hintBuilding.
  ///
  /// In ko, this message translates to:
  /// **'건물을 선택하세요'**
  String get hintBuilding;

  /// No description provided for @selectFloor.
  ///
  /// In ko, this message translates to:
  /// **'층 선택'**
  String get selectFloor;

  /// No description provided for @hintFloor.
  ///
  /// In ko, this message translates to:
  /// **'몇 층인가요?'**
  String get hintFloor;

  /// No description provided for @touchPin.
  ///
  /// In ko, this message translates to:
  /// **'위치를 터치하여 핀을 고정하세요'**
  String get touchPin;

  /// No description provided for @detailLocation.
  ///
  /// In ko, this message translates to:
  /// **'위치 세부 정보 (선택)'**
  String get detailLocation;

  /// No description provided for @errorBuilding.
  ///
  /// In ko, this message translates to:
  /// **'건물을 선택해 주세요.'**
  String get errorBuilding;

  /// No description provided for @errorFloor.
  ///
  /// In ko, this message translates to:
  /// **'층수를 선택해주세요.'**
  String get errorFloor;

  /// No description provided for @building_main.
  ///
  /// In ko, this message translates to:
  /// **'본관'**
  String get building_main;

  /// No description provided for @building_tam.
  ///
  /// In ko, this message translates to:
  /// **'탐구관'**
  String get building_tam;

  /// No description provided for @building_hyeong.
  ///
  /// In ko, this message translates to:
  /// **'형설관'**
  String get building_hyeong;

  /// No description provided for @building_chang.
  ///
  /// In ko, this message translates to:
  /// **'창조관'**
  String get building_chang;

  /// No description provided for @building_ye.
  ///
  /// In ko, this message translates to:
  /// **'예지관'**
  String get building_ye;

  /// No description provided for @building_gyeon.
  ///
  /// In ko, this message translates to:
  /// **'견우관'**
  String get building_gyeon;

  /// No description provided for @building_jig.
  ///
  /// In ko, this message translates to:
  /// **'직녀관'**
  String get building_jig;

  /// No description provided for @building_other.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get building_other;

  /// No description provided for @floor_etc.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get floor_etc;

  /// No description provided for @photoTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진'**
  String get photoTitle;

  /// No description provided for @photoMaxError.
  ///
  /// In ko, this message translates to:
  /// **'사진은 최대 {max}장까지만 업로드 가능합니다.'**
  String photoMaxError(Object max);

  /// No description provided for @photoPermissionError.
  ///
  /// In ko, this message translates to:
  /// **'카메라 접근 권한이 없습니다.'**
  String get photoPermissionError;

  /// No description provided for @photoNoSelection.
  ///
  /// In ko, this message translates to:
  /// **'선택된 사진이 없습니다.'**
  String get photoNoSelection;

  /// No description provided for @photoSourceCamera.
  ///
  /// In ko, this message translates to:
  /// **'촬영'**
  String get photoSourceCamera;

  /// No description provided for @photoSourceGallery.
  ///
  /// In ko, this message translates to:
  /// **'갤러리'**
  String get photoSourceGallery;

  /// No description provided for @finalConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'등록하기'**
  String get finalConfirmTitle;

  /// No description provided for @finalConfirmLabelTitle.
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get finalConfirmLabelTitle;

  /// No description provided for @finalConfirmLabelLocation.
  ///
  /// In ko, this message translates to:
  /// **'위치'**
  String get finalConfirmLabelLocation;

  /// No description provided for @finalConfirmLabelPhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진'**
  String get finalConfirmLabelPhoto;

  /// No description provided for @finalConfirmPhotoCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}장'**
  String finalConfirmPhotoCount(Object count);

  /// No description provided for @finalConfirmSubmit.
  ///
  /// In ko, this message translates to:
  /// **'등록하기'**
  String get finalConfirmSubmit;

  /// No description provided for @finalConfirmSuccess.
  ///
  /// In ko, this message translates to:
  /// **'등록되었습니다.'**
  String get finalConfirmSuccess;

  /// No description provided for @finalConfirmErrorInterpret.
  ///
  /// In ko, this message translates to:
  /// **'서버 응답을 해석할 수 없습니다.'**
  String get finalConfirmErrorInterpret;

  /// No description provided for @infoTitle.
  ///
  /// In ko, this message translates to:
  /// **'기본 정보'**
  String get infoTitle;

  /// No description provided for @infoLabelTitle.
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get infoLabelTitle;

  /// No description provided for @infoHintTitle.
  ///
  /// In ko, this message translates to:
  /// **'제목을 입력하세요'**
  String get infoHintTitle;

  /// No description provided for @infoErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'제목을 입력해주세요.'**
  String get infoErrorTitle;

  /// No description provided for @infoLabelContent.
  ///
  /// In ko, this message translates to:
  /// **'설명'**
  String get infoLabelContent;

  /// No description provided for @infoHintContent.
  ///
  /// In ko, this message translates to:
  /// **'내용을 설명해 주세요'**
  String get infoHintContent;

  /// No description provided for @infoErrorContent.
  ///
  /// In ko, this message translates to:
  /// **'설명을 입력해주세요.'**
  String get infoErrorContent;

  /// No description provided for @registerFound.
  ///
  /// In ko, this message translates to:
  /// **'습득한 분실물 등록'**
  String get registerFound;

  /// No description provided for @version.
  ///
  /// In ko, this message translates to:
  /// **'버전'**
  String get version;

  /// No description provided for @privacyPolicy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 처리방침'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In ko, this message translates to:
  /// **'이용약관'**
  String get termsOfService;

  /// No description provided for @licenses.
  ///
  /// In ko, this message translates to:
  /// **'라이선스'**
  String get licenses;

  /// No description provided for @agreeTermsOfService.
  ///
  /// In ko, this message translates to:
  /// **'이용약관에 동의합니다.'**
  String get agreeTermsOfService;

  /// No description provided for @agreePrivacyPolicy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 처리방침에 동의합니다.'**
  String get agreePrivacyPolicy;

  /// No description provided for @viewDetails.
  ///
  /// In ko, this message translates to:
  /// **'내용확인'**
  String get viewDetails;

  /// No description provided for @ageConfirmation.
  ///
  /// In ko, this message translates to:
  /// **'만 14세 이상입니다.'**
  String get ageConfirmation;

  /// No description provided for @locationFormat.
  ///
  /// In ko, this message translates to:
  /// **'{building} {floor}'**
  String locationFormat(Object building, Object floor);

  /// No description provided for @noFounditems.
  ///
  /// In ko, this message translates to:
  /// **'등록된 분실물이 없습니다.'**
  String get noFounditems;

  /// No description provided for @passwordChangedSuccessfully.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 성공적으로 변경되었습니다.'**
  String get passwordChangedSuccessfully;

  /// No description provided for @currentPassword.
  ///
  /// In ko, this message translates to:
  /// **'현재 비밀번호'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In ko, this message translates to:
  /// **'새 비밀번호'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In ko, this message translates to:
  /// **'새 비밀번호 확인'**
  String get confirmNewPassword;

  /// No description provided for @changePasswordError.
  ///
  /// In ko, this message translates to:
  /// **'기존 비밀번호가 틀렸습니다.'**
  String get changePasswordError;

  /// No description provided for @account.
  ///
  /// In ko, this message translates to:
  /// **'계정'**
  String get account;

  /// No description provided for @deleteAccount.
  ///
  /// In ko, this message translates to:
  /// **'계정 삭제'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In ko, this message translates to:
  /// **'계정이 성공적으로 삭제되었습니다.'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In ko, this message translates to:
  /// **'정말로 계정을 삭제하시겠습니까?\n이 작업은 되돌릴 수 없습니다.'**
  String get deleteAccountWarning;

  /// No description provided for @cancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get cancel;

  /// No description provided for @hideResolved.
  ///
  /// In ko, this message translates to:
  /// **'해결된 글 숨기기'**
  String get hideResolved;

  /// No description provided for @sort.
  ///
  /// In ko, this message translates to:
  /// **'정렬'**
  String get sort;

  /// No description provided for @sortLatest.
  ///
  /// In ko, this message translates to:
  /// **'최신순'**
  String get sortLatest;

  /// No description provided for @sortOldest.
  ///
  /// In ko, this message translates to:
  /// **'오래된순'**
  String get sortOldest;

  /// No description provided for @sortAccuracy.
  ///
  /// In ko, this message translates to:
  /// **'정확도순'**
  String get sortAccuracy;

  /// No description provided for @filter.
  ///
  /// In ko, this message translates to:
  /// **'필터'**
  String get filter;

  /// No description provided for @filterBuilding.
  ///
  /// In ko, this message translates to:
  /// **'건물별'**
  String get filterBuilding;

  /// No description provided for @filterFloor.
  ///
  /// In ko, this message translates to:
  /// **'층별'**
  String get filterFloor;

  /// No description provided for @filterApplied.
  ///
  /// In ko, this message translates to:
  /// **'필터 적용됨'**
  String get filterApplied;

  /// No description provided for @resolved.
  ///
  /// In ko, this message translates to:
  /// **'해결됨'**
  String get resolved;

  /// No description provided for @markResolved.
  ///
  /// In ko, this message translates to:
  /// **'해결됨으로 표시'**
  String get markResolved;

  /// No description provided for @publishLost.
  ///
  /// In ko, this message translates to:
  /// **'잃어버린 분실물 게시하기'**
  String get publishLost;

  /// No description provided for @expectedLocation.
  ///
  /// In ko, this message translates to:
  /// **'예상 위치'**
  String get expectedLocation;

  /// No description provided for @iDontKnow.
  ///
  /// In ko, this message translates to:
  /// **'모르겠음'**
  String get iDontKnow;

  /// No description provided for @enterResendEmail.
  ///
  /// In ko, this message translates to:
  /// **'회원가입 시 입력했던 이메일을 확인해주세요.'**
  String get enterResendEmail;

  /// No description provided for @notification.
  ///
  /// In ko, this message translates to:
  /// **'알림'**
  String get notification;

  /// No description provided for @noNotifications.
  ///
  /// In ko, this message translates to:
  /// **'새로운 알림이 없습니다.'**
  String get noNotifications;

  /// No description provided for @notificationReportTitle.
  ///
  /// In ko, this message translates to:
  /// **'새로운 제보'**
  String get notificationReportTitle;

  /// No description provided for @notificationReportIntro.
  ///
  /// In ko, this message translates to:
  /// **'{author}로 부터 온 사용자님의 잃어버린 분실물에 대한 제보'**
  String notificationReportIntro(Object author);

  /// No description provided for @notificationReportViewOriginal.
  ///
  /// In ko, this message translates to:
  /// **'원본 게시글 보기'**
  String get notificationReportViewOriginal;

  /// No description provided for @notificationReportMessage.
  ///
  /// In ko, this message translates to:
  /// **'{building} 근처에서 물건을 찾았다는 제보가 있어요.'**
  String notificationReportMessage(Object building);

  /// No description provided for @display.
  ///
  /// In ko, this message translates to:
  /// **'디스플레이'**
  String get display;

  /// No description provided for @theme.
  ///
  /// In ko, this message translates to:
  /// **'테마'**
  String get theme;

  /// No description provided for @lightMode.
  ///
  /// In ko, this message translates to:
  /// **'라이트모드'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In ko, this message translates to:
  /// **'다크모드'**
  String get darkMode;

  /// No description provided for @systemMode.
  ///
  /// In ko, this message translates to:
  /// **'시스템 설정'**
  String get systemMode;

  /// No description provided for @matchingTime.
  ///
  /// In ko, this message translates to:
  /// **'매칭 일시'**
  String get matchingTime;

  /// No description provided for @foundSimilarItem.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 분실물을 발견했어요!'**
  String get foundSimilarItem;

  /// No description provided for @similarItemDetected.
  ///
  /// In ko, this message translates to:
  /// **'회원님이 등록하신 분실물과 유사한 습득물이 포착되었습니다.'**
  String get similarItemDetected;

  /// No description provided for @checkMyLost.
  ///
  /// In ko, this message translates to:
  /// **'내 분실물 확인'**
  String get checkMyLost;

  /// No description provided for @viewFoundItem.
  ///
  /// In ko, this message translates to:
  /// **'발견된 습득물 보기'**
  String get viewFoundItem;

  /// No description provided for @author.
  ///
  /// In ko, this message translates to:
  /// **'작성자'**
  String get author;

  /// No description provided for @newMatching.
  ///
  /// In ko, this message translates to:
  /// **'새로운 매칭'**
  String get newMatching;

  /// No description provided for @newReport.
  ///
  /// In ko, this message translates to:
  /// **'새로운 리포트'**
  String get newReport;

  /// No description provided for @description.
  ///
  /// In ko, this message translates to:
  /// **'상세 내용'**
  String get description;

  /// No description provided for @reportSimilarItem.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 물건 제보하기'**
  String get reportSimilarItem;

  /// No description provided for @searching.
  ///
  /// In ko, this message translates to:
  /// **'찾는 중'**
  String get searching;

  /// No description provided for @estimatedLocation.
  ///
  /// In ko, this message translates to:
  /// **'예상 위치'**
  String get estimatedLocation;

  /// No description provided for @location.
  ///
  /// In ko, this message translates to:
  /// **'위치'**
  String get location;

  /// No description provided for @signupTermsAgreement.
  ///
  /// In ko, this message translates to:
  /// **'회원가입을 할 경우, Pingo의 {terms}에 동의하고 {privacy}을 확인한 것으로 간주됩니다.'**
  String signupTermsAgreement(String terms, String privacy);

  /// No description provided for @deletePost.
  ///
  /// In ko, this message translates to:
  /// **'게시물 삭제'**
  String get deletePost;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In ko, this message translates to:
  /// **'정말로 이 게시물을 삭제하시겠습니까?'**
  String get deleteConfirmMessage;

  /// No description provided for @delete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get delete;

  /// No description provided for @postDeleted.
  ///
  /// In ko, this message translates to:
  /// **'게시물이 성공적으로 삭제되었습니다.'**
  String get postDeleted;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
