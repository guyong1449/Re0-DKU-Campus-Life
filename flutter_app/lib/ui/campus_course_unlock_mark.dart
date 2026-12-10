part of 'campus_tree.dart';

class CourseUnlockMark extends StatelessWidget {
  const CourseUnlockMark({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 620),
        builder: (context, progress, _) {
          final opened = progress >= .28;
          final pop = Curves.easeOutBack.transform(progress);
          return SizedBox(
            height: 39,
            width: 42,
            child: Stack(alignment: Alignment.center, children: [
              Transform.scale(
                scale: .76 + pop * .24,
                child: Icon(
                    opened ? Icons.lock_open_rounded : Icons.lock_rounded,
                    key: ValueKey(opened),
                    size: 27,
                    color: seafoam),
              ),
              if (opened)
                Positioned(
                  right: 1,
                  top: 1,
                  child: Transform.scale(
                    scale: pop,
                    child: const Icon(Icons.auto_awesome,
                        size: 15, color: _focusInk),
                  ),
                ),
            ]),
          );
        },
      );
}
