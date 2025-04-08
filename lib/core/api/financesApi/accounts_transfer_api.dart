import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class AccountsTransferApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getAccountsTransfersRequest(
      DateTime startDate, DateTime endDate) async {
    final url = URLS.finances.accountsTransfers;
    final formatedUrl = url.replaceAll('http://127.0.0.1:8000/', '');

    final formattedStartDate =
        '${startDate.year}-${startDate.month}-${startDate.day}';
    final formattedEndDate = '${endDate.year}-${endDate.month}-${endDate.day}';
    final uri = Uri.http('127.0.0.1:8000', formatedUrl,
        {'date_from': formattedStartDate, 'date_to': formattedEndDate});
    return _client.get(uri);
  }
}
