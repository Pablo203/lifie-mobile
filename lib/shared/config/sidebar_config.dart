class SubscriptionsTypes {
  static const String finances = 'finances';
}

const sidebarConfig = {
  'finances': {
    'summaries': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.SUMMARIES',
      'path': '/finances/summmaries',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.finances,
    },
    'expenses': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.EXPENSES',
      'path': '/finances/expenses',
      'requiresSubscription': false,
      'subscriptionTypeRequired': ''
    },
    'incomes': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.INCOMES',
      'path': '/finances/incomes',
      'requiresSubscription': false,
      'subscriptionTypeRequired': ''
    },
    'categories': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.CATEGORIES',
      'path': '/finances/categories',
      'requiresSubscription': false,
      'subscriptionTypeRequired': ''
    },
    'accounts': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.ACCOUNTS',
      'path': '/finances/accounts',
      'requiresSubscription': false,
      'subscriptionTypeRequired': ''
    },
    'accounts_transfers': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.ACCOUNTS_TRANSFERS',
      'path': '/finances/accounts-transfers',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.finances
    },
    'budgets': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.BUDGETS',
      'path': '/finances/budgets',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.finances
    },
    'reccuring_expenses': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.RECCURING_EXPENSES',
      'path': '/finances/reccuring-expenses',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.finances
    },
    'reccuring_incomes': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.RECCURING_INCOMES',
      'path': '/finances/reccuring-incomes',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.finances
    },
    'credits': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.CREDITS',
      'path': '/finances/credits',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.finances
    },
    'settings': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.SETTINGS',
      'path': '/finances/settings',
      'requiresSubscription': false,
      'subscriptionTypeRequired': ''
    },
  }
};
