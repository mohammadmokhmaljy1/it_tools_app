import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/constants/app_assets.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/presentation/widgets/order_card.dart';

class MyOrdersPage extends ConsumerStatefulWidget {
  const MyOrdersPage({super.key});

  @override
  ConsumerState<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends ConsumerState<MyOrdersPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _currentOrdersCount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLabel = _currentOrdersCount > 0
        ? 'الحالية ($_currentOrdersCount)'
        : 'الحالية';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_forward_ios,
            color: Colors.black87,
            size: 20,
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRouter.home);
            }
          },
        ),
        title: const Text(
          'طلباتي',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: const Color(0xFF0077B6),
                unselectedLabelColor: Colors.grey,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 14,
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: currentLabel),
                  const Tab(text: 'السابقة'),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // scope=current
                _OrdersScopeList(
                  isCurrentScope: true,
                  onCountLoaded: (count) {
                    if (mounted && _currentOrdersCount != count) {
                      setState(() => _currentOrdersCount = count);
                    }
                  },
                ),
                // scope=past
                const _OrdersScopeList(isCurrentScope: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdersScopeList extends ConsumerStatefulWidget {
  final bool isCurrentScope;
  final ValueChanged<int>? onCountLoaded;

  const _OrdersScopeList({required this.isCurrentScope, this.onCountLoaded});

  @override
  ConsumerState<_OrdersScopeList> createState() => _OrdersScopeListState();
}

class _OrdersScopeListState extends ConsumerState<_OrdersScopeList>
    with AutomaticKeepAliveClientMixin {
  static const int _pageSize = 6;

  final ScrollController _scrollController = ScrollController();

  List<Order> _allScopedOrders = const [];
  List<Order> _visibleOrders = const [];
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  int _currentPage = 1;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 150) {
      _loadNextPage();
    }
  }

  Future<void> _loadFirstPage() async {
    if (!mounted) return;
    setState(() {
      _isInitialLoading = true;
      _currentPage = 1;
    });

    final ordersRepo = ref.read(ordersRepositoryProvider);
    final fetched = await ordersRepo.getOrders(isOpen: widget.isCurrentScope);

    if (!mounted) return;
    widget.onCountLoaded?.call(fetched.length);

    setState(() {
      _allScopedOrders = fetched;
      _visibleOrders = fetched.take(_pageSize).toList(growable: false);
      _isInitialLoading = false;
    });
  }

  Future<void> _loadNextPage() async {
    if (_isLoadingMore || _isInitialLoading) return;
    if (_visibleOrders.length >= _allScopedOrders.length) return;

    setState(() => _isLoadingMore = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;
    final nextPage = _currentPage + 1;
    final nextCount = nextPage * _pageSize;

    setState(() {
      _currentPage = nextPage;
      _visibleOrders = _allScopedOrders.take(nextCount).toList(growable: false);
      _isLoadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_visibleOrders.isEmpty) {
      return RefreshIndicator(
        color: const Color(0xFF0077B6),
        onRefresh: _loadFirstPage,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.12),
            _OrdersEmptyState(
              isCurrentScope: widget.isCurrentScope,
              onStartShopping: () => context.go(AppRouter.home),
            ),
          ],
        ),
      );
    }

    final hasMore = _visibleOrders.length < _allScopedOrders.length;

    return RefreshIndicator(
      color: const Color(0xFF0077B6),
      onRefresh: _loadFirstPage,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: _visibleOrders.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          if (index >= _visibleOrders.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }

          final order = _visibleOrders[index];
          return OrderCard(
            order: order,
            onTap: () => context.push('${AppRouter.orders}/${order.id}'),
          );
        },
      ),
    );
  }
}

class _OrdersEmptyState extends StatelessWidget {
  final bool isCurrentScope;
  final VoidCallback onStartShopping;

  const _OrdersEmptyState({
    required this.isCurrentScope,
    required this.onStartShopping,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          AppAssets.emptyOrders,
          height: 150,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Container(
            width: 110,
            height: 110,
            decoration: const BoxDecoration(
              color: Color(0xFFE3F2FD),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 52,
              color: Color(0xFF0077B6),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          isCurrentScope ? 'لا توجد طلبات حالية' : 'لا توجد طلبات سابقة',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          isCurrentScope
              ? 'طلباتك النشطة وقيد التوصيل ستظهر هنا بمجرد إتمام أول طلب.'
              : 'سجل طلباتك المكتملة والملغاة سيظهر هنا.',
          style: const TextStyle(fontSize: 13, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: 200,
          height: 48,
          child: ElevatedButton(
            onPressed: onStartShopping,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0077B6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text(
              'ابدأ التسوق',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
