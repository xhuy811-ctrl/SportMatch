
import 'package:sportmatch/features/admin/home/domain/entities/restaurant.dart';
import 'package:sportmatch/features/admin/home/domain/repositories/restaurant_repository.dart';

class UpdateRestaurant{
  final RestaurantRepository repository;

  UpdateRestaurant(this.repository);

  Future<void> call(Restaurant restaurant) async {
    await repository.updateRestaurant(restaurant);
  }

}