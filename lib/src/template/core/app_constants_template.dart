class AppConstantsTemplate {
  const AppConstantsTemplate._();

  static String content({required String appName}) =>
      '''
class AppConstants {
  const AppConstants.();

  static const String appName = '$appName';
}
''';
}
