import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;

class StreamService {
  static final client = StreamChatClient(
    'u75ck6r4c4jk', // Your API key
    logLevel: Level.INFO,
  );

  static Future<void> connectUser() async {
    final user = FirebaseAuth.instance.currentUser;
    
    // Problem 1: Handle null user
    if (user == null) {
      //throw Exception('StreamService Error: Firebase user is null.');
      return;
    }

    //
    // 🔴 CRITICAL: YOU MUST FIX THIS TOKEN
    //
    // The token below is for user_id: "tutorial-flutter"
    // Your code is trying to connect with user_id: user.uid (from Firebase)
    // This mismatch will cause the connection to fail.
    //
    // TO FIX:
    // 1. Print your Firebase user.uid (print(user.uid);)
    // 2. Go to your Stream Dashboard -> Token Generator
    // 3. Paste your Firebase user.uid into the 'User ID' field
    // 4. Generate a new token
    // 5. Paste that new token here
    //
   // const devToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoidHV0b3JpYWwtZmx1dHRlciJ9.S-MJpoSwDiqyXpUURgO5wVqJ4vKlIVFLSEyrFYCOE1c';

    await client.connectUser(
      User(
        id: user.uid,
        extraData: {
          'name': user.displayName ?? 'Anonymous',
          'image': user.photoURL ??
              'https://ui-avatars.com/api/?name=${user.displayName ?? 'User'}',
        },
      ),
       client.devToken(user.uid).rawValue, // Replace this with your new, correct token
    );
  }

  static Future<void> disconnect() async {
    await client.disconnectUser();
  }

}