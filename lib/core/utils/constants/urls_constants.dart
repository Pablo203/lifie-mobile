import 'package:lifie_mobile/env.dart';

String baseApp = isDevMode ? 'http://127.0.0.1:8000' : 'https://dev.lifie.pl';
String noHttpBaseApp = isDevMode ? '127.0.0.1:8000' : 'dev.lifie.pl';

const apiPart = '/api';

String baseApiUrl = '$baseApp$apiPart';
