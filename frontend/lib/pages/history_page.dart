/// This file is part of the Sandy Andryanto Resto Application.
///
/// Author:     Sandy Andryanto <sandy.andryanto.official@gmail.com>
/// Copyright:  2025
///
/// For full copyright and license information,
/// please view the LICENSE.md file distributed with this source code.
///
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:frontend/utils/api.dart';
import 'package:frontend/utils/nav.dart';
import 'package:frontend/widgets/net_image.dart';
import 'package:frontend/pages/history_detail_page.dart';
import 'package:shimmer/shimmer.dart';

class MyHistoryPage extends StatefulWidget {
  const MyHistoryPage({super.key});

  @override
  MyHistoryPageState createState() => MyHistoryPageState();
}

class MyHistoryPageState extends State<MyHistoryPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String search = "";
  int limit = 10;
  int page = 1;
  bool loading = true;
  bool hasMore = true;
  bool isSearching = false;
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    loadData(reset: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !loading &&
          hasMore) {
        loadData();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Loads the first page (reset) or the next page. A search / refresh restarts
  // from page 1 and replaces the list instead of appending to it.
  Future<void> loadData({bool reset = false}) async {
    if (!mounted) return;
    if (reset) {
      page = 1;
      hasMore = true;
      items = [];
    }
    final requestedPage = page;
    final requestedSearch = search;
    setState(() {
      loading = true;
    });
    try {
      final body = await Api.get(
        '/api/history/list',
        query: {
          'page': requestedPage.toString(),
          'limit': limit.toString(),
          if (requestedSearch.isNotEmpty) 'search': requestedSearch,
        },
      );
      if (!mounted) return;
      // ignore the answer of an outdated search
      if (requestedSearch != search) return;
      final itemsCast = toMapList(body);
      setState(() {
        loading = false;
        items = [...items, ...itemsCast];
        hasMore = itemsCast.length >= limit;
        page = requestedPage + 1;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        hasMore = false;
      });
      handleApiError(context, e);
    }
  }

  void gotToDetail(String id) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HistoryDetailPage(historyId: id)),
    );
  }

  String _formatDate(dynamic value) {
    final parsed = DateTime.tryParse(value?.toString() ?? '');
    if (parsed == null) return value?.toString() ?? '-';
    return DateFormat('yyyy-MM-dd HH:mm').format(parsed.toLocal());
  }

  Widget _buildCardShimmer() {
    return Card(
      color: const Color(0xffF8F8FF),
      margin: EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                alignment: Alignment.center,
                child: Shimmer.fromColors(
                  baseColor: Colors.grey,
                  highlightColor: Colors.white54,
                  child: Container(
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              flex: 9,
              child: Container(
                alignment: Alignment.center,
                child: Shimmer.fromColors(
                  baseColor: Colors.grey,
                  highlightColor: Colors.white54,
                  child: Container(
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> item) {
    return Card(
      color: const Color(0xffF8F8FF),
      margin: EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TableRowWidget(
              label: 'Order ID',
              value: item["order_number"].toString(),
              space: 65,
            ),
            TableRowWidget(
              label: 'Order Type',
              value: item["order_type"].toString(),
              space: 48,
            ),
            TableRowWidget(
              label: 'Order Date',
              value: _formatDate(item["created_at"]),
              space: 48,
            ),
            TableRowWidget(
              label: 'Customer Name',
              value: item["customer_name"].toString(),
              space: 10,
            ),
            TableRowWidget(
              label: 'Cashier Name',
              value: item["cashier_name"].toString(),
              space: 23,
            ),
            if (item["order_type"].toString() == 'Dine In')
              TableRowWidget(
                label: 'Table Number',
                value: item["table_number"].toString(),
                space: 23,
              ),
            TableRowWidget(
              label: 'Total Item',
              value: item["total_item"].toString(),
              space: 48,
            ),
            TableRowWidget(
              label: 'Total Paid',
              value: money(item["total_paid"]),
              space: 48,
            ),
            Container(
              width: double.infinity,
              height: 50,
              margin: EdgeInsets.only(top: 25),
              child: ElevatedButton.icon(
                onPressed: () {
                  gotToDetail(item['_id'].toString());
                },
                style: ElevatedButton.styleFrom(
                  iconColor: Colors.white,
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                icon: const Icon(Icons.search),
                label: const Text(
                  'View Detail',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (loading && items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16.0),
        children: List.generate(8, (_) => _buildCardShimmer()),
      );
    }
    if (items.isEmpty) {
      return const Center(child: Text('No orders found'));
    }
    return RefreshIndicator(
      onRefresh: () => loadData(reset: true),
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == items.length) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child:
                    hasMore
                        ? const CircularProgressIndicator()
                        : const Text('No more items'),
              ),
            );
          }
          return _buildCard(items[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f9fa),
      appBar: AppBar(
        title:
            isSearching
                ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search...',
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    search = value.trim();
                    _debounce?.cancel();
                    _debounce = Timer(const Duration(milliseconds: 400), () {
                      loadData(reset: true);
                    });
                  },
                )
                : const Text('History'),
        actions: [
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: () {
              final wasSearching = isSearching;
              setState(() {
                if (isSearching) {
                  _searchController.clear();
                }
                isSearching = !isSearching;
              });
              if (wasSearching && search != '') {
                search = '';
                loadData(reset: true);
              }
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }
}

class TableRowWidget extends StatelessWidget {
  final double space;
  final String label;
  final String value;

  const TableRowWidget({
    super.key,
    required this.label,
    required this.value,
    required this.space,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label),
          SizedBox(width: space),
          Text(':'),
          Expanded(
            child: Align(alignment: Alignment.centerLeft, child: Text(value)),
          ),
        ],
      ),
    );
  }
}
