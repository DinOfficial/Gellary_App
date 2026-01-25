class UserListModel {
  final List<User> users;

  UserListModel({required this.users});

  factory UserListModel.fromJson(Map<String, dynamic> json) {
   var users = json['users'] as List;
   List<User> userList = users.map((user) => User.fromJson(user)).toList();
   return UserListModel(users: userList);
  }
}


class User {
  final int? id;
  final String? firstName;
  final String? lastName;
  final int ?age;
  final String? gender;
  final String? email;
  final String? phoneNumber;
  final String? image;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.gender,
    required this.email,
    required this.phoneNumber,
    required this.image,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      age: json['age'],
      gender: json['gender'],
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      image: json['image'],
    );
  }
}
