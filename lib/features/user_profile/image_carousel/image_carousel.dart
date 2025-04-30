import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

class ImageCarouselDialog extends StatefulWidget {
  final String? imagePath;

  const ImageCarouselDialog({Key? key, this.imagePath}) : super(key: key);

  @override
  State<ImageCarouselDialog> createState() => _ImageCarouselDialogState();
}

class _ImageCarouselDialogState extends State<ImageCarouselDialog> {
  int _current = 0;

  final List<String> imagePaths = [
    'assets/img/profile-imgs/avataaars_1.png',
    'assets/img/profile-imgs/avataaars_2.png',
    'assets/img/profile-imgs/avataaars_3.png',
    'assets/img/profile-imgs/avataaars_4.png',
    'assets/img/profile-imgs/avataaars_5.png',
    'assets/img/profile-imgs/avataaars_6.png',
    'assets/img/profile-imgs/avataaars_7.png',
    'assets/img/profile-imgs/avataaars_8.png',
    'assets/img/profile-imgs/avataaars_9.png',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('__COMPONENTS__.USER_PROFILE.CHANGE_PHOTO')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 250,
            width: double.maxFinite,
            child: CarouselSlider(
              options: CarouselOptions(
                initialPage: imagePaths.indexOf(widget.imagePath!),
                height: 250.0,
                enlargeCenterPage: true,
                onPageChanged: (index, _) {
                  setState(() {
                    _current = index;
                  });
                },
              ),
              items: imagePaths.map((path) {
                return Image.asset(
                  path,
                  fit: BoxFit.cover,
                  width: double.infinity,
                );
              }).toList(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr('__COMPONENTS__.USER_PROFILE.CLOSE')),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(imagePaths[_current]),
          child: Text(context.tr('__COMPONENTS__.USER_PROFILE.SAVE')),
        ),
      ],
    );
  }
}
