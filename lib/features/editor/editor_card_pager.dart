part of 'editor_page.dart';

class _EditorCardPager extends StatefulWidget {
  const _EditorCardPager({
    super.key,
    required this.lines,
    required this.selectedIndex,
    required this.keyboardOpen,
    required this.itemBuilder,
    required this.onSelected,
  });

  final List<StoryLine> lines;
  final int selectedIndex;
  final bool keyboardOpen;
  final IndexedWidgetBuilder itemBuilder;
  final ValueChanged<int> onSelected;

  @override
  State<_EditorCardPager> createState() => _EditorCardPagerState();
}

class _EditorCardPagerState extends State<_EditorCardPager> {
  late final _controller = PageController(
    initialPage: widget.selectedIndex,
    keepPage: false,
  );
  bool _syncing = false;

  @override
  void didUpdateWidget(covariant _EditorCardPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.hasClients &&
        _controller.page?.round() == widget.selectedIndex) {
      return;
    }
    _syncing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_controller.hasClients) _controller.jumpToPage(widget.selectedIndex);
      _syncing = false;
    });
  }

  void _move(int delta) {
    if (!_controller.hasClients) return;
    final target = widget.selectedIndex + delta;
    if (target < 0 || target >= widget.lines.length) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(target);
      return;
    }
    unawaited(
      _controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: PageView.builder(
          controller: _controller,
          itemCount: widget.lines.length,
          onPageChanged: (index) {
            if (!_syncing && index < widget.lines.length) {
              widget.onSelected(index);
            }
          },
          findChildIndexCallback: (key) {
            final index = widget.lines.indexOf(
              (key as ObjectKey).value as StoryLine,
            );
            return index < 0 ? null : index;
          },
          itemBuilder: (context, index) => SingleChildScrollView(
            key: ObjectKey(widget.lines[index]),
            primary: false,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: SizedBox(
                  width: double.infinity,
                  child: widget.itemBuilder(context, index),
                ),
              ),
            ),
          ),
        ),
      ),
      if (!widget.keyboardOpen)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: '上一张卡片',
              onPressed: widget.selectedIndex == 0 ? null : () => _move(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '${widget.selectedIndex + 1} / ${widget.lines.length}',
              ),
            ),
            IconButton(
              tooltip: '下一张卡片',
              onPressed: widget.selectedIndex == widget.lines.length - 1
                  ? null
                  : () => _move(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
    ],
  );
}
