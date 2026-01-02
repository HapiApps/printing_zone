import 'package:aruu_billing/utils/sized_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomerFieldWidgets {
  // Icon Button
  static Widget iconButton(
      {required BuildContext context,
      required String toolTip,
      required String icon,
      required void Function() onPressed}) {
    return SizedBox(
      width: 135,
      child: Padding(
        padding: const EdgeInsets.only(right: 4, top: 0, bottom: 0,left: 4),
        child: Tooltip(
          message: toolTip,
          child: InkWell(
            onTap: onPressed,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: Colors.white,
                  child: SvgPicture.asset(
                    icon,
                    width: 37,
                    height: 37,
                  ),
                ),
                3.width,
                SizedBox(
                  width: 98,
                  child: Text(
                    toolTip,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
