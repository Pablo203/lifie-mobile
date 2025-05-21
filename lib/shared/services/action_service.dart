import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/finances/account_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/accounts_transfer_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/budget_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/category_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/credits_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/expenses_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/incomes_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/reccuring_expenses_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/reccuring_incomes_repository.dart';

class ActionService {
  final BuildContext context;
  final Function()? onStateChanged;

  ActionService(this.context, {this.onStateChanged});

  Future<void> runAction(String actionName) async {
    switch (actionName) {
      case 'addAccount':
        final response = await FinancesAccountRepository(context).addAccount();
        if (response && onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'addCategory':
        final response =
            await FinancesCategoryRepository(context).addCategory();
        if (response && onStateChanged != null) {
          onStateChanged!();
        }
        break;

      case 'addReccuringExpense':
        final response = await FinancesReccuringExpensesRepository(context)
            .addReccuringExpense();
        if (response && onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'addReccuringIncome':
        final response = await FinancesReccuringIncomesRepository(context)
            .addReccuringIncome();
        if (response && onStateChanged != null) {
          onStateChanged!();
        }
        break;

      case 'addBudget':
        final response = await FinancesBudgetRepository(context).addBudget();
        if (response && onStateChanged != null) {
          onStateChanged!();
        }
        break;

      case 'addAccountsTransfer':
        final response = await FinancesAccountsTransferRepository(context)
            .addAccountsTransfer();
        if (response && onStateChanged != null) {
          onStateChanged!();
        }
        break;

      case 'addCredit':
        final response = await FinancesCreditsRepository(context).addCredit();
        if (response && onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'addExpense':
        final response = await FinancesExpensesRepository(context).addExpense();
        if (response && onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'addIncome':
        final response = await FinancesIncomesRepository(context).addIncome();
        if (response && onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'changeCategoryExpense':
        await FinancesExpensesRepository(context).changeExpenseCategory();
        if (onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'changeAccountExpense':
        await FinancesExpensesRepository(context).changeExpenseAccount();
        if (onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'changeCategoryIncome':
        await FinancesIncomesRepository(context).changeIncomeCategory();
        if (onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'changeAccountIncome':
        await FinancesIncomesRepository(context).changeIncomeAccount();
        if (onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'changeExcludeFromBalanceAccount':
        await FinancesAccountRepository(context).changeExcludeFromBalance();
        if (onStateChanged != null) {
          onStateChanged!();
        }
        break;
      case 'markCreditsAsPaid':
        await FinancesCreditsRepository(context).markCreditsAsPaid();
        if (onStateChanged != null) {
          onStateChanged!();
        }
        break;
    }
  }
}
