import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/widgets/feedback/app_toast.dart';
import 'models/home_models.dart';

/// Navigates from CMS `link` objects on slides/banners.
void openHomeLink(BuildContext context, HomeLink? link) {
  if (link == null) return;

  switch (link.type) {
    case HomeLinkType.product:
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.productDetail, arguments: link.value);
      return;
    case HomeLinkType.brand:
      Navigator.of(context).pushNamed(
        AppRoutes.brandProducts,
        arguments: {'brandId': link.value, 'companyId': ''},
      );
      return;
    case HomeLinkType.company:
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.companyBrands, arguments: link.value);
      return;
    case HomeLinkType.offer:
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.offerDetail, arguments: {'offerId': link.value});
      return;
    case HomeLinkType.url:
      AppToast.warning(context, title: 'External link', message: link.value);
      return;
  }
}
