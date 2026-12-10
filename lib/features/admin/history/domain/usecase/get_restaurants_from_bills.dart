
import 'package:sportmatch/features/admin/history/domain/entities/bill.dart';
import 'package:sportmatch/features/admin/home/domain/entities/restaurant.dart';
import 'package:sportmatch/features/admin/home/domain/repositories/restaurant_repository.dart';

class GetRestaurantsFromBills {
  final RestaurantRepository restaurantRepo;
  GetRestaurantsFromBills(this.restaurantRepo);
  Future<List<Restaurant>> call(List<Bill> bills) async {
    final futures = bills.map((bill) => restaurantRepo.getRestaurant(bill.resid));
    final result = await Future.wait(futures);
    return result.whereType<Restaurant>().toList();
  }
}