import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/subscriptions_api.dart';
import 'package:lifie_mobile/data/repositories/finances/category_repository.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  ViewService vs = ViewService();
  bool enableDelete = false;
  bool enableDetails = false;
  bool enableEdit = false;

  bool selectionEnabled = false;

  bool isLoading = true;
  String? error;
  List<dynamic> categories = [];
  List<String> selectedIds = [];

  @override
  void initState() {
    super.initState();

    checkSubscriptions();
    getCategories();
    vs.objID = [];

    isLoading = false;
  }

  Future<void> checkSubscriptions() async {
    final response = await SubscriptionsApi().getSubscriptionsRequest();
    var data = json.decode(response.body);
    var subscriptionsData = data['data'][0];
    final bool isFinanceSubscription = subscriptionsData['finances'];

    setState(() {
      enableDelete = isFinanceSubscription;
      enableDetails = isFinanceSubscription;
      enableEdit = isFinanceSubscription;
    });
  }

  Future<void> getCategories() async {
    final response = await FinancesCategoryRepository(context).getCategories();
    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        categories = data['data'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoggedWidget(
        body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
                    : financesCategories()));
  }

  financesCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionBarWidget(
            viewName: 'financesCategories', onStateChanged: getCategories),
        Container(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Text(context.tr('__DATAGRIDS__.NAMES.CATEGORIES'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: getCategories,
            child: ListView(
              children: [...categories.map((account) => categoryCard(account))],
            ),
          ),
        ),
      ],
    );
  }

  Widget categoryCard(category) {
    final String color = category['color'];
    final List<String> rgb = color.substring(4, color.length - 1).split(', ');
    final categoryID = category['id'];

    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: InkWell(
        onTap: () {
          if (enableEdit && !selectionEnabled) {
            context.go('/finances/categories/$categoryID');
          }

          if (selectionEnabled) {
            if (vs.objID.contains(categoryID)) {
              vs.objID.remove(categoryID);
              setState(() {
                selectedIds = vs.objID;
              });
              if (vs.objID.isEmpty) {
                setState(() {
                  selectionEnabled = false;
                });
              }
            } else {
              vs.objID.add(categoryID);
              setState(() {
                selectedIds = vs.objID;
              });
            }
          }
        },
        onLongPress: () {
          setState(() {
            selectionEnabled = true;
          });
          if (!vs.objID.contains(categoryID)) {
            vs.objID.add(categoryID);
          }
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: vs.objID.contains(categoryID)
                ? Colors.blue.withAlpha(50)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, int.parse(rgb[0]),
                      int.parse(rgb[1]), int.parse(rgb[2])),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(
                width: 10,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      utf8.decode(category['name'].toString().codeUnits),
                      style: const TextStyle(fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    )
                  ],
                ),
              ),
              if (enableDelete || enableDetails)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) async {
                    switch (value) {
                      case 'details':
                        context.go('/finances/categories/details/$categoryID');
                        break;
                      case 'delete':
                        final response =
                            await FinancesCategoryRepository(context)
                                .deleteCategory(categoryID);
                        if (response) {
                          await getCategories();
                        }
                        break;
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    List<PopupMenuItem<String>> items = [];

                    if (enableDetails) {
                      items.add(
                        PopupMenuItem<String>(
                          value: 'details',
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline),
                              const SizedBox(width: 8),
                              Text(
                                  context.tr('__COMPONENTS__.DATAGRID.DETAIL')),
                            ],
                          ),
                        ),
                      );
                    }

                    if (enableDelete) {
                      items.add(
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              const SizedBox(width: 8),
                              Text(
                                context.tr('__COMPONENTS__.DATAGRID.DELETE'),
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return items;
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
