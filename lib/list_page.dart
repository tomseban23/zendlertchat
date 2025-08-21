// import 'dart:convert';


// import 'package:flutter/material.dart';
// import 'package:grpc_chat/chatpage.dart';
// import 'package:grpc_chat/model/models.dart';

// import 'package:http/http.dart' as http;

// class UserSearchPage extends StatefulWidget {
//   final int currentUserId;

//   const UserSearchPage({super.key, required this.currentUserId});

//   @override
//   State<UserSearchPage> createState() => _UserSearchPageState();
// }

// class _UserSearchPageState extends State<UserSearchPage> with TickerProviderStateMixin {
//   List<UserModel> users = [];
//   bool isLoading = false;
//   String errorMessage = '';
//   bool hasLoadedUsers = false;
  
//   late AnimationController _fadeController;
//   late Animation<double> _fadeAnimation;

//   final TextEditingController searchController = TextEditingController();
//   final FocusNode searchFocusNode = FocusNode();

//   @override
//   void initState() {
//     super.initState();
    
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
//     );

//     // When search bar is focused (clicked), fetch users if not fetched yet
//     searchFocusNode.addListener(() {
//       if (searchFocusNode.hasFocus && !hasLoadedUsers) {
//         _fetchUsers();
//       }
//     });
//   }

//   @override
//   void dispose() {
//     searchController.dispose();
//     searchFocusNode.dispose();
//     _fadeController.dispose();
//     super.dispose();
//   }

//   Future<void> _fetchUsers() async {
//     setState(() {
//       isLoading = true;
//       errorMessage = '';
//     });

//     final url = Uri.parse('http://192.168.164.250:3000/users');

//     try {
//       final response = await http.get(url);
//       if (response.statusCode == 200) {
//         final List<dynamic> data = json.decode(response.body);

//         // Exclude current user from the list
//         final filteredUsers = data
//             .map((u) => UserModel.fromJson(u))
//             .where((user) => user.id != widget.currentUserId)
//             .toList();

//         setState(() {
//           users = filteredUsers;
//           hasLoadedUsers = true;
//         });
//         _fadeController.forward();
//       } else {
//         setState(() {
//           errorMessage = 'Failed to fetch users: ${response.statusCode}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         errorMessage = 'Error: $e';
//       });
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }

//   void _openChatWithUser(UserModel user) {
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(
//         builder: (context) => ChatPage (
//           currentUserId: widget.currentUserId,
//           chatPartnerId: user.id,
//           chatPartnerName: user.username, // Pass the username
          
//         ),
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               color: Theme.of(context).primaryColor.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.search,
//               size: 64,
//               color: Theme.of(context).primaryColor.withOpacity(0.6),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text(
//             'Find People to Chat',
//             style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[800],
//             ),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             'Tap the search bar above to discover users\nand start new conversations',
//             textAlign: TextAlign.center,
//             style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//               color: Colors.grey[600],
//               height: 1.5,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildErrorState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               color: Colors.red.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.error_outline,
//               size: 64,
//               color: Colors.red.withOpacity(0.6),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text(
//             'Oops! Something went wrong',
//             style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[800],
//             ),
//           ),
//           const SizedBox(height: 12),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 32),
//             child: Text(
//               errorMessage,
//               textAlign: TextAlign.center,
//               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                 color: Colors.grey[600],
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton.icon(
//             onPressed: _fetchUsers,
//             icon: const Icon(Icons.refresh),
//             label: const Text('Try Again'),
//             style: ElevatedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNoUsersFound() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               color: Colors.orange.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.person_search,
//               size: 64,
//               color: Colors.orange.withOpacity(0.6),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text(
//             'No Users Found',
//             style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[800],
//             ),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             'Try adjusting your search term\nto find more people',
//             textAlign: TextAlign.center,
//             style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//               color: Colors.grey[600],
//               height: 1.5,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final filteredUsers = users.where((user) {
//       final query = searchController.text.toLowerCase();
//       return user.username.toLowerCase().contains(query);
//     }).toList();

//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.grey[800],
//         title: Text(
//           'Find People',
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             color: Colors.grey[800],
//           ),
//         ),
//         centerTitle: true,
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(1),
//           child: Container(
//             height: 1,
//             color: Colors.grey[200],
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           // Search Bar Section
//           Container(
//             color: Colors.white,
//             padding: const EdgeInsets.all(16),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.grey[100],
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(
//                   color: searchFocusNode.hasFocus 
//                     ? Theme.of(context).primaryColor 
//                     : Colors.transparent,
//                   width: 1.5,
//                 ),
//               ),
//               child: TextField(
//                 controller: searchController,
//                 focusNode: searchFocusNode,
//                 decoration: InputDecoration(
//                   prefixIcon: Icon(
//                     Icons.search,
//                     color: Colors.grey[600],
//                   ),
//                   hintText: 'Search for users to chat with...',
//                   hintStyle: TextStyle(color: Colors.grey[500]),
//                   border: InputBorder.none,
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 16,
//                   ),
//                 ),
//                 onChanged: (_) {
//                   setState(() {}); // To update filtered user list on typing
//                 },
//               ),
//             ),
//           ),
          
//           // Results Section
//           Expanded(
//             child: isLoading
//                 ? const Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         CircularProgressIndicator(),
//                         SizedBox(height: 16),
//                         Text(
//                           'Loading users...',
//                           style: TextStyle(
//                             color: Colors.grey,
//                             fontSize: 16,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : errorMessage.isNotEmpty
//                     ? _buildErrorState()
//                     : (!hasLoadedUsers
//                         ? _buildEmptyState()
//                         : filteredUsers.isEmpty
//                             ? _buildNoUsersFound()
//                             : FadeTransition(
//                                 opacity: _fadeAnimation,
//                                 child: ListView.separated(
//                                   padding: const EdgeInsets.all(16),
//                                   itemCount: filteredUsers.length,
//                                   separatorBuilder: (context, index) =>
//                                       const SizedBox(height: 8),
//                                   itemBuilder: (context, index) {
//                                     final user = filteredUsers[index];
//                                     return Container(
//                                       decoration: BoxDecoration(
//                                         color: Colors.white,
//                                         borderRadius: BorderRadius.circular(16),
//                                         boxShadow: [
//                                           BoxShadow(
//                                             color: Colors.grey.withOpacity(0.1),
//                                             blurRadius: 8,
//                                             offset: const Offset(0, 2),
//                                           ),
//                                         ],
//                                       ),
//                                       child: Material(
//                                         color: Colors.transparent,
//                                         child: InkWell(
//                                           borderRadius: BorderRadius.circular(16),
//                                           onTap: () => _openChatWithUser(user),
//                                           child: Padding(
//                                             padding: const EdgeInsets.all(16),
//                                             child: Row(
//                                               children: [
//                                                 // Avatar
//                                                 Container(
//                                                   width: 50,
//                                                   height: 50,
//                                                   decoration: BoxDecoration(
//                                                     gradient: LinearGradient(
//                                                       colors: [
//                                                         Theme.of(context).primaryColor,
//                                                         Theme.of(context).primaryColor.withOpacity(0.7),
//                                                       ],
//                                                       begin: Alignment.topLeft,
//                                                       end: Alignment.bottomRight,
//                                                     ),
//                                                     shape: BoxShape.circle,
//                                                   ),
//                                                   child: Center(
//                                                     child: Text(
//                                                       user.username.isNotEmpty
//                                                           ? user.username[0].toUpperCase()
//                                                           : '?',
//                                                       style: const TextStyle(
//                                                         color: Colors.white,
//                                                         fontSize: 20,
//                                                         fontWeight: FontWeight.bold,
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ),
//                                                 const SizedBox(width: 16),
                                                
//                                                 // User Info
//                                                 Expanded(
//                                                   child: Column(
//                                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                                     children: [
//                                                       Text(
//                                                         user.username,
//                                                         style: const TextStyle(
//                                                           fontSize: 16,
//                                                           fontWeight: FontWeight.w600,
//                                                           color: Colors.black87,
//                                                         ),
//                                                       ),
//                                                       const SizedBox(height: 4),
//                                                       Text(
//                                                         'Tap to start chatting',
//                                                         style: TextStyle(
//                                                           fontSize: 14,
//                                                           color: Colors.grey[600],
//                                                         ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                 ),
                                                
//                                                 // Arrow Icon
//                                                 Icon(
//                                                   Icons.arrow_forward_ios,
//                                                   size: 16,
//                                                   color: Colors.grey[400],
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               )),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:async';
import 'dart:convert';

import 'package:aizen/chatpage.dart';
import 'package:aizen/const.dart';
import 'package:aizen/model/models.dart';
import 'package:aizen/src/generated/chat.pbgrpc.dart';
import 'package:flutter/material.dart';


import 'package:http/http.dart' as http;

class UserSearchPage extends StatefulWidget {
  final int currentUserId;
   final ChatServiceClient client; 

  const UserSearchPage({super.key, required this.currentUserId,required this.client,});

  @override
  State<UserSearchPage> createState() => _UserSearchPageState();
}

class _UserSearchPageState extends State<UserSearchPage> with TickerProviderStateMixin {
  List<UserModel> users = []; // All users list fetched on search
  List<UserModel> chattedUsers = []; // Chatted before users list shown initially

  bool isLoading = false; // Loading for all users
  bool isLoadingChattedUsers = false; // Loading for chatted users

  String errorMessage = '';
  bool showAllUsers = false; // Toggle between chattedUsers / users UI

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Timer _refreshTimer;
  bool isFirstLoad = true;


  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

@override
void initState() {
  super.initState();

  _fadeController = AnimationController(
    duration: const Duration(milliseconds: 300),
    vsync: this,
  );
  _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
    CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
  );

  // Only start polling after initial fetch is done
  _fetchChattedUsers().then((_) {
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!showAllUsers && !isLoadingChattedUsers) {
        _fetchChattedUsers();
      }
    });
  });

  searchFocusNode.addListener(() {
    if (searchFocusNode.hasFocus && !showAllUsers) {
      _fetchUsers();
      setState(() {
        showAllUsers = true;
      });
    }
  });
}



@override
void dispose() {
  _refreshTimer.cancel();
  searchController.dispose();
  searchFocusNode.dispose();
  _fadeController.dispose();
  super.dispose();
}



 Future<void> _fetchChattedUsers() async {
  setState(() {
    if (isFirstLoad) {
      isLoadingChattedUsers = true;
    }
    errorMessage = '';
  });

  try {
    final request = ContactRequest()..userId = widget.currentUserId;

    final response = await widget.client.getContacts(request);

    final List<UserModel> filteredUsers = response.contacts
        .where((c) => c.id != widget.currentUserId)
        .map((c) => UserModel(id: c.id, username: c.username))
        .toList();

    setState(() {
      chattedUsers = filteredUsers;
      if (isFirstLoad) {
        _fadeController.forward();
      }
    });
  } catch (e) {
    setState(() {
      errorMessage = 'Error fetching contacts: $e';
    });
  } finally {
    setState(() {
      if (isFirstLoad) {
        isLoadingChattedUsers = false;
        isFirstLoad = false;
      }
    });
  }
}



  Future<void> _fetchUsers() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    final url = Uri.parse('$baseUrl/users');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        final filteredUsers = data
            .map((u) => UserModel.fromJson(u))
            .where((user) => user.id != widget.currentUserId)
            .toList();

        setState(() {
          users = filteredUsers;
        });
        _fadeController.forward();
      } else {
        setState(() {
          errorMessage = 'Failed to fetch users: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _openChatWithUser(UserModel user) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ChatPage(
        currentUserId: widget.currentUserId,
        chatPartnerId: user.id,
        chatPartnerName: user.username,chatService: widget.client,
        // ✅ pass the gRPC client!
      ),
    ),
  );
}


  Widget _buildUserTile(UserModel user) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openChatWithUser(user),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).primaryColor,
                        Theme.of(context).primaryColor.withOpacity(0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      user.username.isNotEmpty ? user.username[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // User Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.username,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap to start chatting',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow Icon
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search,
              size: 64,
              color: Theme.of(context).primaryColor.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Find People to Chat',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tap the search bar above to discover users\nand start new conversations',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Oops! Something went wrong',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              if (showAllUsers) {
                _fetchUsers();
              } else {
                _fetchChattedUsers();
              }
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoUsersFound() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_search,
              size: 64,
              color: Colors.orange.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Users Found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Try adjusting your search term\nto find more people',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.toLowerCase();

    final filteredUsers = users.where((user) => user.username.toLowerCase().contains(query)).toList();
    final filteredChattedUsers = chattedUsers.where((user) => user.username.toLowerCase().contains(query)).toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey[800],
        title: Text(
          'Find People',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.grey[200],
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Bar Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: searchFocusNode.hasFocus
                      ? Theme.of(context).primaryColor
                      : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: TextField(
                controller: searchController,
                focusNode: searchFocusNode,
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey[600],
                  ),
                  hintText: 'Search for users to chat with...',
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                onChanged: (_) {
                  setState(() {}); // Refresh for search filtering
                },
              ),
            ),
          ),

          // Results Section
          Expanded(
            child: (isLoadingChattedUsers || isLoading)
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Loading users...',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : errorMessage.isNotEmpty
                    ? _buildErrorState()
                    : (!showAllUsers
    ? (filteredChattedUsers.isEmpty
        ? _buildNoUsersFound()
        : FadeTransition(
            opacity: _fadeAnimation,
            child: RefreshIndicator(
              onRefresh: _fetchChattedUsers, // <-- async function!
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: filteredChattedUsers.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final user = filteredChattedUsers[index];
                  return _buildUserTile(user);
                },
              ),
            ),
          )
      )

                        : (filteredUsers.isEmpty
                            ? _buildNoUsersFound()
                            : FadeTransition(
                                opacity: _fadeAnimation,
                                child: ListView.separated(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: filteredUsers.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 8),
                                  itemBuilder: (context, index) {
                                    final user = filteredUsers[index];
                                    return _buildUserTile(user);
                                  },
                                ),
                              ))),
          ),
        ],
      ),
    );
  }
}
