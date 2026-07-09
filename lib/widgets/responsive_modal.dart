import 'package:flutter/material.dart';

const _maxModalWidth = 500.0;

Future<T?> showResponsiveBottomSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext) builder,
  bool isScrollControlled = true,
}) {
  final isDesktop = MediaQuery.of(context).size.width >= 768;

  if (isDesktop) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => Center(
        child: SizedBox(
          width: _maxModalWidth,
          child: Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: builder(ctx),
            ),
          ),
        ),
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    builder: builder,
  );
}