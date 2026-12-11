import 'package:flutter/material.dart';
import 'package:sportmatch/features/admin/history/data/data/bill_remote_datasouce.dart';
import 'package:sportmatch/features/admin/history/data/respositories/bill_repository_impl.dart';
import 'package:sportmatch/features/admin/history/domain/entities/bill.dart';
import 'package:sportmatch/features/admin/history/domain/usecase/get_bills_by_uid.dart';
import 'package:sportmatch/features/admin/history/domain/usecase/get_restaurants_from_bills.dart';
import 'package:sportmatch/features/admin/history/presentation/widget/list_data_history.dart';
import 'package:sportmatch/features/admin/home/data/data/restaurant_remote_datasource.dart';
import 'package:sportmatch/features/admin/home/data/repositories/restaurant_repository_impl.dart';
import 'package:sportmatch/features/admin/home/domain/entities/restaurant.dart';
import 'package:sportmatch/features/admin/home/domain/usecase/update_restaurant.dart';
import 'package:sportmatch/features/admin/home/presentation/pages/detail_restaurant.dart';

class HistoryPage extends StatefulWidget {
  final String uid;
  const HistoryPage({super.key, required this.uid});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final _remoteBill = BillsRemoteDataSourceImpl();
  late final _repoBill = BillRepositoryImpl(_remoteBill);
  late final _getAllBillsByUid = GetAllBillsByUid(_repoBill);
  late final _remoteRestaurant = RestaurantsRemoteDataSourceImpl();
  late final _repoRestaurant = RestaurantRepositoryImpl(_remoteRestaurant);
  late final _getRestaurantsFromBill = GetRestaurantsFromBills(_repoRestaurant);
  late final _updateRestaurant = UpdateRestaurant(_repoRestaurant);
  late List<Bill> listBill;
  late List<Restaurant> listRestaurantFromBill;
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final bills = await _getAllBillsByUid(widget.uid);
    final restaurants = await _getRestaurantsFromBill(bills);
    setState(() {
      listBill = bills;
      listRestaurantFromBill = restaurants;
      isLoading = false;
    });
  }

  void openDetailRestaurant(Restaurant restaurant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailRestaurantPage(
          restaurant: restaurant,
          updateRestaurant: _updateRestaurant,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trận đấu của tôi'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListDataHistory(
              listBill: listBill,
              listRestaurantFromBill: listRestaurantFromBill,
              openDetailRestaurant: openDetailRestaurant,
            ),
    );
  }
}
