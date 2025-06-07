import 'package:lifie_mobile/env.dart';

String baseApp = isDevMode
    ? 'http://127.0.0.1:8000'
    : isProdMode
        ? 'https://app.lifie.pl'
        : 'https://dev.lifie.pl';
String noHttpBaseApp = isDevMode
    ? '127.0.0.1:8000'
    : isProdMode
        ? 'app.lifie.pl'
        : 'dev.lifie.pl';

const apiPart = '/api';

String baseApiUrl = '$baseApp$apiPart';
