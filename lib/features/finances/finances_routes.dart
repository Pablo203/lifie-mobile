import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/features/finances/details/account_details_page.dart';
import 'package:lifie_mobile/features/finances/details/budget_details_page.dart';
import 'package:lifie_mobile/features/finances/details/category_details_page.dart';
import 'package:lifie_mobile/features/finances/details/credits_details_page.dart';
import 'package:lifie_mobile/features/finances/pages/accounts_page.dart';
import 'package:lifie_mobile/features/finances/pages/accounts_transfers_page.dart';
import 'package:lifie_mobile/features/finances/pages/budget_page.dart';
import 'package:lifie_mobile/features/finances/pages/categories_page.dart';
import 'package:lifie_mobile/features/finances/pages/credits_page.dart';
import 'package:lifie_mobile/features/finances/pages/expenses_page.dart';
import 'package:lifie_mobile/features/finances/pages/finances_settings_page.dart';
import 'package:lifie_mobile/features/finances/pages/incomes_page.dart';
import 'package:lifie_mobile/features/finances/pages/reccuring_expenses_page.dart';
import 'package:lifie_mobile/features/finances/pages/reccuring_incomes_page.dart';
import 'package:lifie_mobile/features/finances/pages/summaries_page.dart';
import 'package:lifie_mobile/shared/widgets/edit_widget.dart';

final financesRoutes = [
  GoRoute(
    path: '/finances/summmaries',
    builder: (context, state) => SummariesPage(),
  ),
  GoRoute(
    path: '/finances/expenses',
    builder: (context, state) => ExpensesPage(),
  ),
  GoRoute(
    path: '/finances/expenses/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(objectID: id, editConfigID: 'financesExpenses');
    },
  ),
  GoRoute(
    path: '/finances/incomes',
    builder: (context, state) => IncomesPage(),
  ),
  GoRoute(
    path: '/finances/incomes/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(objectID: id, editConfigID: 'financesIncomes');
    },
  ),
  GoRoute(
    path: '/finances/categories',
    builder: (context, state) => CategoriesPage(),
  ),
  GoRoute(
    path: '/finances/categories/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(objectID: id, editConfigID: 'financesCategories');
    },
  ),
  GoRoute(
    path: '/finances/categories/details/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return CategoryDetailsPage(objectID: id);
    },
  ),
  GoRoute(
    path: '/finances/accounts',
    builder: (context, state) => AccountsPage(),
  ),
  GoRoute(
    path: '/finances/accounts/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(objectID: id, editConfigID: 'financesAccounts');
    },
  ),
  GoRoute(
    path: '/finances/accounts/details/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return AccountDetailsPage(objectID: id);
    },
  ),
  GoRoute(
    path: '/finances/accounts-transfers',
    builder: (context, state) => AccountsTransfersPage(),
  ),
  GoRoute(
    path: '/finances/accounts-transfers/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(
          objectID: id, editConfigID: 'financesAccountsTransfers');
    },
  ),
  GoRoute(
    path: '/finances/budgets',
    builder: (context, state) => BudgetPage(),
  ),
  GoRoute(
    path: '/finances/budgets/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(objectID: id, editConfigID: 'financesBudgets');
    },
  ),
  GoRoute(
    path: '/finances/budgets/details/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return BudgetDetailsPage(objectID: id);
    },
  ),
  GoRoute(
    path: '/finances/reccuring-expenses/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(
          objectID: id, editConfigID: 'financesReccuringExpenses');
    },
  ),
  GoRoute(
    path: '/finances/reccuring-expenses',
    builder: (context, state) => ReccuringExpensesPage(),
  ),
  GoRoute(
    path: '/finances/reccuring-expenses/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(
          objectID: id, editConfigID: 'financesReccuringExpenses');
    },
  ),
  GoRoute(
    path: '/finances/reccuring-incomes/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(objectID: id, editConfigID: 'financesReccuringIncomes');
    },
  ),
  GoRoute(
    path: '/finances/reccuring-incomes',
    builder: (context, state) => ReccuringIncomesPage(),
  ),
  GoRoute(
    path: '/finances/credits',
    builder: (context, state) => CreditsPage(),
  ),
  GoRoute(
    path: '/finances/credits/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return EditWidget(objectID: id, editConfigID: 'financesCredits');
    },
  ),
  GoRoute(
    path: '/finances/credits/details/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return CreditsDetailsPage(objectID: id);
    },
  ),
  GoRoute(
    path: '/finances/settings',
    builder: (context, state) => FinancesSettingsPage(),
  ),
];
