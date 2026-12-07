/// This file is part of the Sandy Andryanto Resto Application.
///
/// Author:     Sandy Andryanto <sandy.andryanto.official@gmail.com>
/// Copyright:  2025
///
/// For full copyright and license information,
/// please view the LICENSE.md file distributed with this source code.
///
import 'package:flutter/material.dart';
import 'package:frontend/utils/api.dart';
import 'package:frontend/utils/nav.dart';
import 'package:frontend/widgets/net_image.dart';
import 'package:frontend/pages/checkout_page.dart';
import 'package:frontend/widgets/rating_widget.dart';
import 'package:shimmer/shimmer.dart';
import 'package:frontend/widgets/alert.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  MyHomePageState createState() => MyHomePageState();
}

class MyHomePageState extends State<MyHomePage> {
  int totalDineIn = 0;
  int totalOrder = 0;
  int totalTakeAway = 0;
  int maxRating = 0;
  double totalSale = 0.0;
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> tables = [];
  bool loading = true;
  bool checkout = false;

  Future<void> loadData() async {
    if (!mounted) return;
    setState(() {
      loading = true;
    });
    try {
      final body = await Api.get('/api/home/summary');
      if (!mounted) return;
      final productsCast = toMapList(body['products']);
      final tableCast = toMapList(body['tables']);
      setState(() {
        loading = false;
        totalDineIn = toInt(body['total_dine_in']);
        totalOrder = toInt(body['total_orders']);
        totalTakeAway = toInt(body['total_take_away']);
        totalSale = toDouble(body['total_sales']);
        products = productsCast;
        tables = tableCast;
        // products are sorted by rating DESC, so the first one is the max
        maxRating = productsCast.isEmpty ? 0 : toInt(productsCast[0]['rating']);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
      });
      handleApiError(context, e);
    }
  }

  void goToCheckOut(String tableNumber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutPage(tableNumber: tableNumber),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Widget _buildRow(int offset) {
    int limit = 3;
    int end = (offset + limit > tables.length) ? tables.length : offset + limit;
    final padding = limit - (end - offset);
    List<Widget> itemWidgets =
        tables.sublist(offset, end).map((item) {
          return Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(5.0),
              margin: EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.grey.shade400),
              ),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Text(
                    item['name'],
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  NetImage(
                    'https://5an9y4lf0n50.github.io/demo-images/demo-resto/table.png',
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                  ),
                  Text(
                    int.parse(item['status'].toString()) == 1
                        ? 'Available'
                        : 'Reserved',
                    style: TextStyle(
                      color:
                          int.parse(item['status'].toString()) == 1
                              ? Colors.green
                              : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 20,
                    margin: EdgeInsets.only(top: 15),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (int.parse(item['status'].toString()) == 0) {
                          goToCheckOut(item['name']);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        iconColor: Colors.white,
                        backgroundColor:
                            int.parse(item['status'].toString()) == 0
                                ? Colors.green
                                : Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      label: const Text(
                        'Checkout',
                        style: TextStyle(fontSize: 10, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList();

    // keep a short last row aligned with the full ones
    for (var i = 0; i < padding; i++) {
      itemWidgets.add(
        const Expanded(flex: 1, child: SizedBox(width: 0)),
      );
    }

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: itemWidgets);
  }

  Widget _buildRowShimmer() {
    return Row(
      children: [
        Expanded(
          flex: 1,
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
        SizedBox(width: 12),
        Expanded(
          flex: 1,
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
        SizedBox(width: 12),
        Expanded(
          flex: 1,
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
      ],
    );
  }

  Widget _buildCard(Map<String, dynamic> menu) {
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
                child: NetImage(menu['image']),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              flex: 9,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu['name'],
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: Colors.deepOrangeAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$' + money(menu['price']),
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  RatingWidget(
                    maxRating: maxRating,
                    rating: int.parse(menu['rating'].toString()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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

  Widget _shimmerLoader() {
    return Expanded(
      child: Center(
        child: Shimmer.fromColors(
          baseColor: Colors.grey,
          highlightColor: const Color(0xffFFF5EE),
          child: Container(
            width: 70,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f9fa),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.only(top: 10),
              child: MyAlert(
                message: "Summary",
                color: Colors.blueAccent,
                icon: Icons.dashboard,
              ),
            ),
            Card(
              color: const Color(0xffF8F8FF),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children:
                      loading
                          ? [
                            _shimmerLoader(),
                            _shimmerLoader(),
                            _shimmerLoader(),
                            _shimmerLoader(),
                          ]
                          : [
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 3.0),
                                    child: Icon(
                                      Icons.shop,
                                      size: 32,
                                      color: const Color(0xff198754),
                                    ),
                                  ),
                                  Text(
                                    'Revenue',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xff198754),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '\$$totalSale',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xff198754),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 3.0),
                                    child: Icon(
                                      Icons.shopping_cart,
                                      size: 32,
                                      color: const Color(0xff0d6efd),
                                    ),
                                  ),
                                  Text(
                                    'Orders',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xff0d6efd),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '$totalOrder Sales',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xff0d6efd),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 3.0),
                                    child: Icon(
                                      Icons.coffee,
                                      size: 32,
                                      color: const Color(0xffdc3545),
                                    ),
                                  ),
                                  Text(
                                    'Dine In',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xffdc3545),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '$totalDineIn Orders',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xffdc3545),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 3.0),
                                    child: Icon(
                                      Icons.redeem,
                                      size: 32,
                                      color: const Color(0xff712cf9),
                                    ),
                                  ),
                                  Text(
                                    'Take Away',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xff712cf9),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '$totalTakeAway Orders',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xff712cf9),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 10),
              child: MyAlert(
                message: "Dine In",
                color: Colors.blueAccent,
                icon: Icons.table_restaurant,
              ),
            ),
            Card(
              color: const Color(0xffF8F8FF),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children:
                      loading
                          ? [
                            _buildRowShimmer(),
                            SizedBox(height: 5),
                            _buildRowShimmer(),
                            SizedBox(height: 5),
                            _buildRowShimmer(),
                            SizedBox(height: 5),
                            _buildRowShimmer(),
                          ]
                          : [
                            for (var i = 0; i < tables.length; i += 3) ...[
                              _buildRow(i),
                              SizedBox(height: 5),
                            ],
                          ],
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 10),
              child: MyAlert(
                message: "Favorite Menu",
                color: Colors.blueAccent,
                icon: Icons.fastfood,
              ),
            ),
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
                        : products.asMap().entries.map((entry) {
                          Map<String, dynamic> item = entry.value;
                          return _buildCard(item);
                        }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
