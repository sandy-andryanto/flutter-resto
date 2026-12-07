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
import 'package:frontend/widgets/rating_widget.dart';
import 'package:shimmer/shimmer.dart';

class MyMenuPage extends StatefulWidget {
  const MyMenuPage({super.key});

  @override
  MyMenuPageState createState() => MyMenuPageState();
}

class MyMenuPageState extends State<MyMenuPage> {
  String category = "all";
  int maxRating = 0;
  bool loading = true;
  List<Map<String, dynamic>> items = [];
  List<Map<String, dynamic>> originals = [];
  TextEditingController _searchController = TextEditingController();

  Future<void> loadData() async {
    if (!mounted) return;
    setState(() {
      loading = true;
    });
    try {
      // the API paginates (default 10 rows) - ask for the whole menu
      final body = await Api.get('/api/menu/list', query: {'limit': '1000'});
      if (!mounted) return;
      final itemsCast = toMapList(body);
      setState(() {
        loading = false;
        originals = itemsCast;
        maxRating = itemsCast.isEmpty ? 0 : toInt(itemsCast[0]['rating']);
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
      });
      handleApiError(context, e);
    }
  }

  // category chip + search box are applied together (they used to overwrite each other)
  void _applyFilters() {
    final keyword = _searchController.text.trim().toLowerCase();
    setState(() {
      items =
          originals.where((item) {
            final matchCategory = category == 'all' || item['category'] == category;
            final matchKeyword =
                keyword.isEmpty ||
                item['name'].toString().toLowerCase().contains(keyword) ||
                item['category'].toString().toLowerCase().contains(keyword);
            return matchCategory && matchKeyword;
          }).toList();
    });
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
                    menu['category'],
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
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

  void handleFilter(String value) {
    category = value;
    _applyFilters();
  }

  void handleSearch(String value) {
    _applyFilters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    loadData();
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
              margin: EdgeInsets.symmetric(vertical: 4),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                  onChanged: (value) {
                    handleSearch(value);
                  },
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 4),
              child: Wrap(
                spacing: 3,
                children: [
                  ActionChip(
                    avatar: Icon(
                      Icons.lunch_dining,
                      size: 16,
                      color: Colors.white70,
                    ),
                    backgroundColor:
                        category != 'Appetizer'
                            ? Colors.green
                            : Colors.blueGrey,
                    label: Text(
                      'Appetizer',
                      style: TextStyle(color: Colors.white70),
                    ),
                    onPressed: () {
                      handleFilter('Appetizer');
                    },
                  ),
                  ActionChip(
                    avatar: Icon(
                      Icons.ramen_dining,
                      size: 16,
                      color: Colors.white70,
                    ),
                    backgroundColor:
                        category != 'Main Course'
                            ? Colors.red
                            : Colors.blueGrey,
                    label: Text(
                      'Main Course',
                      style: TextStyle(color: Colors.white70),
                    ),
                    onPressed: () {
                      handleFilter('Main Course');
                    },
                  ),
                  ActionChip(
                    avatar: Icon(Icons.cake, size: 16, color: Colors.white70),
                    backgroundColor:
                        category != 'Dessert'
                            ? Colors.deepOrange
                            : Colors.blueGrey,
                    label: Text(
                      'Dessert',
                      style: TextStyle(color: Colors.white70),
                    ),
                    onPressed: () {
                      handleFilter('Dessert');
                    },
                  ),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 4),
              child: Wrap(
                spacing: 2,
                children: [
                  ActionChip(
                    avatar: Icon(Icons.dining, size: 16, color: Colors.white70),
                    backgroundColor:
                        category != 'all' ? Colors.blue : Colors.blueGrey,
                    label: Text(
                      'All Menu',
                      style: TextStyle(color: Colors.white70),
                    ),
                    onPressed: () {
                      handleFilter('all');
                    },
                  ),
                ],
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
          ],
        ),
      ),
    );
  }
}
