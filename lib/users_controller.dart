import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:project/user_model.dart';
import 'package:project/utils.dart';

class userController{

  Future <UserListModel> fetchUsers() async {
   final response = await http.get(Uri.parse(Urls.usersUrl));


   if(response.statusCode == 200){
     final data = jsonDecode(response.body);
     return UserListModel.fromJson(data);
   }else{
     throw Exception('Failed to load users');
   }
  }
}