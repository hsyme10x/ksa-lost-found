// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get login => 'Login';

  @override
  String get signup => 'Sign Up';

  @override
  String get password => 'Password';

  @override
  String get passwordConfirm => 'Password Confirm';

  @override
  String get email => 'Email';

  @override
  String get studentId => 'Student ID';

  @override
  String get studentIdEmpty => 'Please enter your student ID.';

  @override
  String get realName => 'Real Name';

  @override
  String get name => 'Name';

  @override
  String get nameEmpty => 'Please enter your name.';

  @override
  String get emailInvalidDomainError =>
      'Please enter your @ksa.hs.kr email address.';

  @override
  String get passwordEmpty => 'Please enter your password.';

  @override
  String get passwordLengthError => 'Password must be at least 6 characters.';

  @override
  String get passwordNotMatch => 'The passwords do not match.';

  @override
  String get loginError => 'Invalid username or password.';

  @override
  String get verificationNeeded =>
      'Email verification has not been completed.\nPlease check your inbox or click the verification button.';

  @override
  String get resendVerification => 'Resend verification email';

  @override
  String get accountAlreadyExists => 'The user is already registered.';

  @override
  String get hasAccount => 'Already have an account?';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get confirm => 'OK';

  @override
  String get signupVerificationMailSent => 'Verification email was sent.';

  @override
  String signupVerificationMailText(Object email) {
    return 'We have sent a verification link to your email address $email.\nPlease check your inbox and click the link to complete your registration.';
  }

  @override
  String get unkown => '(Unkown)';

  @override
  String get logout => 'Logout';

  @override
  String get search => 'Search';

  @override
  String get home => 'Home';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String welcomeUser(Object nickname) {
    return 'Hello, $nickname';
  }

  @override
  String get infoCreatedAt => 'Joined at';

  @override
  String get infoUpdatedAt => 'Updated at';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get changePassword => 'Change Password';

  @override
  String get cannotLoad => 'Unable to load';

  @override
  String get lang => 'Language';

  @override
  String get appInfo => 'App Info';

  @override
  String get tabLostTitle => 'Lost Items';

  @override
  String get tabFoundTitle => 'Found Items';

  @override
  String get locationInfo => 'Location Info';

  @override
  String get selectBuilding => 'Select building';

  @override
  String get hintBuilding => 'Please select a building';

  @override
  String get selectFloor => 'Select Floor';

  @override
  String get hintFloor => 'Which floor is it?';

  @override
  String get touchPin => 'Touch the location to fix the pin';

  @override
  String get detailLocation => 'Detailed Location (Optional)';

  @override
  String get errorBuilding => 'Please select a building.';

  @override
  String get errorFloor => 'Please select a floor.';

  @override
  String get building_main => 'Main Building';

  @override
  String get building_tam => 'Tamgugwan';

  @override
  String get building_hyeong => 'Hyeongseolgwan';

  @override
  String get building_chang => 'Changjogwan';

  @override
  String get building_ye => 'Yejigwan';

  @override
  String get building_gyeon => 'Gyeonugwan';

  @override
  String get building_jig => 'Jignyeogwan';

  @override
  String get building_other => 'Other';

  @override
  String get floor_etc => 'Other';

  @override
  String get photoTitle => 'Photos';

  @override
  String photoMaxError(Object max) {
    return 'You can upload up to $max photos.';
  }

  @override
  String get photoPermissionError => 'No camera access permission.';

  @override
  String get photoNoSelection => 'No photos selected.';

  @override
  String get photoSourceCamera => 'Camera';

  @override
  String get photoSourceGallery => 'Gallery';

  @override
  String get finalConfirmTitle => 'Confirm';

  @override
  String get finalConfirmLabelTitle => 'Title';

  @override
  String get finalConfirmLabelLocation => 'Location';

  @override
  String get finalConfirmLabelPhoto => 'Photo';

  @override
  String finalConfirmPhotoCount(Object count) {
    return '$count photos';
  }

  @override
  String get finalConfirmSubmit => 'Submit';

  @override
  String get finalConfirmSuccess => 'Successfully registered.';

  @override
  String get finalConfirmErrorInterpret => 'Invalid server response.';

  @override
  String get infoTitle => 'Basic Info';

  @override
  String get infoLabelTitle => 'Title';

  @override
  String get infoHintTitle => 'Enter a title';

  @override
  String get infoErrorTitle => 'Please enter a title.';

  @override
  String get infoLabelContent => 'Description';

  @override
  String get infoHintContent => 'Please describe the details';

  @override
  String get infoErrorContent => 'Please enter a description.';

  @override
  String get registerFound => 'Register a Found Item';

  @override
  String get version => 'Version';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get licenses => 'Licenses';

  @override
  String get agreeTermsOfService => 'I agree to the Terms of Service.';

  @override
  String get agreePrivacyPolicy => 'I agree to the Privacy Policy.';

  @override
  String get viewDetails => 'Details';

  @override
  String get ageConfirmation => 'I am 14 years old or older.';

  @override
  String locationFormat(Object building, Object floor) {
    return '$building $floor';
  }

  @override
  String get noFounditems => 'There are no registered lost items.';

  @override
  String get passwordChangedSuccessfully =>
      'Your password has been successfully changed.';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get changePasswordError => 'Invalid current password.';

  @override
  String get account => 'Account';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountSuccess =>
      'Your account has been successfully deleted.';

  @override
  String get deleteAccountWarning =>
      'Are you sure you want to delete your account?\nThis action cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get hideResolved => 'Hide resolved';

  @override
  String get sort => 'Sort';

  @override
  String get sortLatest => 'Newest';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get sortAccuracy => 'Most accurate';

  @override
  String get filter => 'Filter';

  @override
  String get filterBuilding => 'By building';

  @override
  String get filterFloor => 'By floor';

  @override
  String get filterApplied => 'Filter applied';

  @override
  String get resolved => 'Resolved';

  @override
  String get markResolved => 'Mark as Resolved';

  @override
  String get publishLost => 'Publish a Lost Item';

  @override
  String get expectedLocation => 'Expected Location';

  @override
  String get iDontKnow => 'Unkown';

  @override
  String get enterResendEmail =>
      'Please check the email address you entered during registration.';

  @override
  String get notification => 'Notification';

  @override
  String get noNotifications => 'No new notifications.';

  @override
  String get notificationReportTitle => 'New Report';

  @override
  String notificationReportIntro(Object author) {
    return 'A report regarding your lost item from $author.';
  }

  @override
  String get notificationReportViewOriginal => 'View the original post here';

  @override
  String notificationReportMessage(Object building) {
    return 'Someone found an item near $building.';
  }

  @override
  String get display => 'Display';

  @override
  String get theme => 'Theme';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get systemMode => 'System Mode';

  @override
  String get matchingTime => 'Matching Date and Time';

  @override
  String get foundSimilarItem => 'We found a similar item!!';

  @override
  String get similarItemDetected =>
      'An item similar to the one you registered has been detected.';

  @override
  String get checkMyLost => 'Check My Lost Item';

  @override
  String get viewFoundItem => 'View Found Item';

  @override
  String get author => 'Author';

  @override
  String get newMatching => 'New Matching';

  @override
  String get newReport => 'New Report';

  @override
  String get description => 'Description';

  @override
  String get reportSimilarItem => 'Report a Similar Item';

  @override
  String get searching => 'Searching';

  @override
  String get estimatedLocation => 'Estimated Location';

  @override
  String get location => 'Location';

  @override
  String signupTermsAgreement(String terms, String privacy) {
    return 'By signing up, you agree to Pingo\'s $terms and acknowledge our $privacy.';
  }

  @override
  String get deletePost => 'Delete Post';

  @override
  String get deleteConfirmMessage =>
      'Are you sure you want to delete this post?';

  @override
  String get delete => 'Delete';

  @override
  String get postDeleted => 'Post deleted successfully.';
}
