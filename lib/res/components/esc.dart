import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EscBackWrapper extends StatelessWidget {
  final Widget child;

  const EscBackWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: {
        LogicalKeySet(LogicalKeyboardKey.escape): const ActivateIntent(),
      },
      child: Actions(
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (intent) async {
              final nav = Navigator.of(context);

              if (nav.canPop()) {
                // 🔙 If not in main page → go back
                nav.pop();
              } else {
                // 🏠 Already in main page → show exit confirmation
                final shouldExit = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Exit App?"),
                    content:
                    const Text("Do you want to exit the application?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("No"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Yes"),
                      ),
                    ],
                  ),
                );
                if (shouldExit == true) {
                  SystemNavigator.pop(); // close app
                }
              }
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: child,
        ),
      ),
    );
  }
}
