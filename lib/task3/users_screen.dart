import 'package:flutter/material.dart';
import 'user.dart';
import 'users_repository.dart';

class UsersScreen extends StatefulWidget {
  final UsersRepository? repository;

  const UsersScreen({super.key, this.repository});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  late final UsersRepository _repository;
  bool _isLoading = true;
  bool _isFromCache = false;
  String? _error;
  List<User> _users = [];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? UsersRepository();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _repository.fetchUsers();
      if (!mounted) return;
      setState(() {
        _users = result.users;
        _isFromCache = result.isFromCache;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Користувачі')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadUsers,
                child: const Text('Повторити'),
              ),
            ],
          ),
        ),
      );
    }

    if (_users.isEmpty) {
      return const Center(child: Text('Список користувачів порожній'));
    }

    return Column(
      children: [
        if (_isFromCache)
          Container(
            width: double.infinity,
            color: Colors.amber.shade100,
            padding: const EdgeInsets.all(8.0),
            child: const Text(
              'Офлайн-режим: показано кешовані дані',
              textAlign: TextAlign.center,
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: _users.length,
            itemBuilder: (context, index) {
              final user = _users[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${user.id}')),
                title: Text(user.name),
                subtitle: Text('${user.email}\n${user.address.city}, ${user.address.street}'),
                isThreeLine: true,
              );
            },
          ),
        ),
      ],
    );
  }
}
