

import 'package:sportmatch/features/admin/history/domain/entities/bill.dart';
import 'package:sportmatch/features/admin/history/domain/respositories/bill_respository.dart';

class AddBill{
  final BillReposiitory repository;
  AddBill(this.repository);
  Future<void> call(Bill bill) => repository.createBill(bill);
}