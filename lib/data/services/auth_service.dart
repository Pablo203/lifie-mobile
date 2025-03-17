import 'package:lifie_mobile/core/utils/jwt.dart';

class AuthService {
  Future<bool> getIsLogged() async {
    final jwt = await getJWT();
    return jwt != null;
  }
}
