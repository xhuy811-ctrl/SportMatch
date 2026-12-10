import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sportmatch/core/data/firebase_remote_datasource.dart';
import 'package:sportmatch/features/admin/profile/data/models/user_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final FirebaseRemoteDS<UserModel> _userDataSource =
      FirebaseRemoteDS<UserModel>(
        collectionName: 'users',
        fromFirestore: UserModel.fromFirestore,
        toFirestore: (user) => user.toJson(),
      );
  bool _isLoading = false;
  String? _roleResult;

  Future<void> _loadRoleAndPermissions() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      setState(() => _roleResult = 'Vui lòng đăng nhập để kiểm tra quyền.');
      return;
    }

    setState(() {
      _isLoading = true;
      _roleResult = null;
    });

    try {
      final result = await _userDataSource.getRoleAndPermissionsById(userId);
      if (!mounted) return;

      setState(() {
        _roleResult =
            'Role: ${result.role ?? "Chưa được gán"}\n'
            'Permissions: ${result.permissions.isEmpty ? "Không có" : result.permissions.join(", ")}';
      });
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() => _roleResult = 'Lỗi Firebase: ${error.message}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //appBar: CustomAppBar(
      //  isSearching: _isSearching,
      //  searchController: _searchController,
      //  onStartSearch: _startSearch,
      //  onStopSearch: _stopSearch,
      //  onReload: _loadRestaurants,
      //  isLoading: isLoading,
      //),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    //if (isLoading) {
    //  return const Center(child: CircularProgressIndicator());
    //}

    //final currentList = _isSearching ? _searchResults : listRestaurants;

    //if (currentList.isEmpty) {
    //  return _isSearching ? NoResult() : EmptyResult();
    //}

    //if (_isSearching) {
    //  return SrearchResultList(
    //    currentList: currentList,
    //    loadRestaurants: _loadRestaurants,
    //    openDetailRestaurant: openDetailRestaurant,
    //    );
    //} else {
    //  return RestaurantGridview(
    //    currentList: currentList,
    //    loadRestaurants: _loadRestaurants,
    //    openDetailRestaurant: openDetailRestaurant,
    //  );
    //}

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: _isLoading ? null : _loadRoleAndPermissions,
            child: const Text('Kiểm tra role và quyền'),
          ),
          if (_isLoading) ...[
            const SizedBox(height: 12),
            const CircularProgressIndicator(),
          ],
          if (_roleResult != null) ...[
            const SizedBox(height: 12),
            Text(_roleResult!, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
