import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_multi_type/image_multi_type.dart';

import 'package:lk_assistant/core/app/app_widget.dart';
import 'package:lk_assistant/core/widgets/app_bar/app_bar_widget.dart';
import 'package:lk_assistant/generated/assets.dart';
import 'package:lk_assistant/router/go_router.dart';

class SplashScreenPage extends StatefulWidget {
  const SplashScreenPage({super.key, this.queryParameters = const {}});

  /// Forwarded to the home route so links like `/?token=...&link=...` keep their params.
  final Map<String, String> queryParameters;

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  @override
  void initState() {
    Future.delayed(const Duration(seconds: 2), () {
      ctx?.pushReplacementNamed(RouteName.home, queryParameters: widget.queryParameters);
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(zeroHeight: true),
      body: SizedBox(
        width: 1.0.sw,
        height: 1.0.sh,
        child: const Center(child: ImageMultiType(url: Assets.iconsLogo)),
      ),
    );
  }
}
