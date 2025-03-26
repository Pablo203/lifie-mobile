class SubscriptionsTypes {
  static const String FINANCES = 'finances';
}

const sidebarConfig = {
  'finances': {
    'summaries': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.SUMMARIES',
      'path': '/finances/summmaries',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.FINANCES,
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
      'subscriptionTypeRequired': SubscriptionsTypes.FINANCES
    },
    'budgets': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.BUDGETS',
      'path': 'finances/budgets',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.FINANCES
    },
    'reccuring_expenses': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.RECCURING_EXPENSES',
      'path': '/finances/reccuring-expenses',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.FINANCES
    },
    'credits': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.CREDITS',
      'path': '/finances/credits',
      'requiresSubscription': true,
      'subscriptionTypeRequired': SubscriptionsTypes.FINANCES
    },
    'settings': {
      'name': '__MENUS_NAMES__.FINANCES_MENU.SETTINGS',
      'path': '/finances/settings',
      'requiresSubscription': false,
      'subscriptionTypeRequired': ''
    },
  }
};
