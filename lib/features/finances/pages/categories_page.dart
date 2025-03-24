import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    isLoading = false;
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
    return ListView(
      children: [],
    );
  }
}
