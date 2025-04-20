import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';
import 'package:lifie_mobile/env.dart';

class AccountsTransferApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getAccountsTransfersRequest(
      DateTime startDate, DateTime endDate) async {
    final url = URLS.finances.accountsTransfers;
    final formatedUrl = url.replaceAll('$baseApp/', '');

    final formattedStartDate =
        '${startDate.year}-${startDate.month}-${startDate.day}';
    final formattedEndDate = '${endDate.year}-${endDate.month}-${endDate.day}';

    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl,
          {'date_from': formattedStartDate, 'date_to': formattedEndDate});
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl,
          {'date_from': formattedStartDate, 'date_to': formattedEndDate});
    }

    return _client.get(uri);
  }
}
