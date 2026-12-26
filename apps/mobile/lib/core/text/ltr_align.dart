import 'package:flutter/widgets.dart';

/// Emails, numbers and codes read left to right, but line up with the Arabic labels.
TextAlign ltrAlign(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? TextAlign.right
    : TextAlign.left;
