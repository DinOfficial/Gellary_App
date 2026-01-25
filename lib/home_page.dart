import 'package:flutter/material.dart';
import 'package:project/user_model.dart';
import 'package:project/users_controller.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  List<User> _users = [];
  int _displayCount = 15;

  void _loadMore() {
    setState(() {
      _displayCount = (_displayCount + 15).clamp(0, _users.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users List')),
      body: FutureBuilder<UserListModel>(
        future: userController().fetchUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            if (_users.isEmpty) {
              _users = snapshot.data!.users;
            }

            final List<User> usersToShow = _users.take(_displayCount).toList();

            return ListView.builder(
              itemCount: usersToShow.length + 1,
              itemBuilder: (context, index) {
                if (index == usersToShow.length) {
                  if (_displayCount < _users.length) {
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        onPressed: _loadMore,
                        child: const Text('Load More'),
                      ),
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                }

                final user = usersToShow[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(user.image!),
                  ),
                  title: Text('${user.firstName} ${user.lastName}'),
                  subtitle: Text(user.email!),
                );
              },
            );
          } else {
            return const Center(child: Text('No users found.'));
          }
        },
      ),
    );
  }
}
