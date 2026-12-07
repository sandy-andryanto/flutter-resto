/// This file is part of the Sandy Andryanto Resto Application.
///
/// Author:     Sandy Andryanto <sandy.andryanto.official@gmail.com>
/// Copyright:  2025
///
/// For full copyright and license information,
/// please view the LICENSE.md file distributed with this source code.
///
///
import 'package:flutter/material.dart';
import 'package:frontend/utils/api.dart';
import 'package:frontend/utils/nav.dart';
import 'package:frontend/widgets/net_image.dart';
import 'package:shimmer/shimmer.dart';

class HistoryDetailPage extends StatelessWidget {
  final String historyId;

  const HistoryDetailPage({super.key, required this.historyId});

  @override
  Widget build(BuildContext context) {
    return MyHistoryDetailPage(historyId: historyId);
  }
}

class MyHistoryDetailPage extends StatefulWidget {
  final String historyId;

  const MyHistoryDetailPage({Key? key, required this.historyId})
    : super(key: key);

  @override
  _MyHistoryDetailPageState createState() => _MyHistoryDetailPageState();
}

class _MyHistoryDetailPageState extends State<MyHistoryDetailPage> {
  bool loading = true;
  List<Map<String, dynamic>> items = [];
  Map<String, dynamic> order = {};

  void goToHistory() {
    Navigator.of(context).pop();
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

  Widget _buildCard(Map<String, dynamic> menu) {
    final priceText = toDouble(menu['price']).toStringAsFixed(2);
    final qtyText = menu['qty'].toString();
    final totalText = toDouble(menu['total']).toStringAsFixed(2);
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
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xfff8f9fa), width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: NetImage(menu['menu_image']),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              flex: 9,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu['menu_name'],
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: Colors.deepOrangeAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$ $priceText x $qtyText',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$ $totalText',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      loading = true;
    });
    try {
      final body = await Api.get(
        '/api/history/detail/${Uri.encodeComponent(widget.historyId)}',
      );
      if (!mounted) return;
      setState(() {
        loading = false;
        items = toMapList(body['cart']);
        order = Map<String, dynamic>.from(body['order'] as Map);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
      });
      handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPaidText =
        loading
            ? '0'
            : money(order['total_paid']);
    return Scaffold(
      backgroundColor: const Color(0xfff8f9fa),
      body: SafeArea(
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(5.0),
              child: Column(
                children:
                    loading
                        ? [
                          _buildCardShimmer(),
                          _buildCardShimmer(),
                          _buildCardShimmer(),
                          _buildCardShimmer(),
                          _buildCardShimmer(),
                        ]
                        : items.asMap().entries.map((entry) {
                          Map<String, dynamic> item = entry.value;
                          return _buildCard(item);
                        }).toList(),
              ),
            ),
            if (!loading)
              Center(
                child: Text(
                  'TOTAL PAID \$ $totalPaidText',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.deepPurple, fontSize: 20),
                ),
              ),
            Container(
              width: double.infinity,
              height: 50,
              margin: EdgeInsets.only(top: 15),
              child: ElevatedButton.icon(
                onPressed: () {
                  goToHistory();
                },
                style: ElevatedButton.styleFrom(
                  iconColor: Colors.white,
                  backgroundColor: Colors.deepOrangeAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                icon: const Icon(Icons.arrow_back),
                label: const Text(
                  'Back To History',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
