import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:sovangels/utils/components/text/app_text.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_json_image.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class LottiePullToRefresh extends StatefulWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const LottiePullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  State<LottiePullToRefresh> createState() => _LottiePullToRefreshState();
}

class _LottiePullToRefreshState extends State<LottiePullToRefresh>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  double pullExtent = 0;
  bool isRefreshing = false;
  bool hasTriggeredRefresh = false;

  static const double triggerHeight = 120;

  late final AnimationController _collapseController;

  @override
  void initState() {
    super.initState();

    _collapseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  Future<void> _startRefresh() async {
    if (!mounted) return;
    setState(() {
      hasTriggeredRefresh = true;
      isRefreshing = true;
    });

    await widget.onRefresh();

    if (!mounted) return;
    // Removed artificial delay for faster UX
    // await Future.delayed(const Duration(milliseconds: 300));

    _resetPull();

    if (!mounted) return;
    setState(() {
      isRefreshing = false;
      hasTriggeredRefresh = false;
    });
  }

  void _resetPull() {
    if (!mounted) return;
    final animation = Tween<double>(begin: pullExtent, end: 0).animate(
      CurvedAnimation(parent: _collapseController, curve: Curves.easeOut),
    );

    animation.addListener(() {
      if (mounted) {
        setState(() {
          pullExtent = animation.value;
        });
      }
    });

    if (mounted) {
      _collapseController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizer = AppSizer(context);
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        /// 🔽 User pulling down
        if (notification is OverscrollNotification &&
            !isRefreshing &&
            notification.overscroll < 0) {
          setState(() {
            pullExtent = (pullExtent - notification.overscroll).clamp(
              0,
              triggerHeight,
            );
          });
        }

        /// ✋ User released scroll
        if (notification is ScrollEndNotification && !isRefreshing) {
          if (pullExtent >= triggerHeight) {
            _startRefresh();
          } else if (pullExtent > 0) {
            _resetPull();
          }
        }

        return false;
      },
      child: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: ClipRect(
              child: SizedBox(
                height: pullExtent,
                child: pullExtent == 0
                    ? const SizedBox.shrink()
                    : Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          if (!hasTriggeredRefresh)
                            Positioned(
                              bottom: 8,
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.arrow_downward,
                                    color: AppColors.black,
                                    size: sizer.w(20),
                                  ),
                                  AppText(
                                    text: AppStrings.pullDownToRefresh(context),
                                    fontSize: sizer.w(14),
                                    color: AppColors.black,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ],
                              ),
                            ),

                          if (hasTriggeredRefresh)
                            SizedBox(
                              height: 85,
                              child: Center(
                                child: Lottie.asset(
                                  AppJsonImage.refreshIndicator,
                                  repeat: true,
                                  animate: true,
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ),

          /// MAIN CONTENT
          SliverFillRemaining(hasScrollBody: true, child: widget.child),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _collapseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
