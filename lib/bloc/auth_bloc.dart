import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: "525951835504-faasnk91mk7lr9uhlak6ppqkd00sjji6.apps.googleusercontent.com",
    scopes: ['email', 'profile'],
  );

  AuthBloc() : super(AuthInitial()) {
    on<GoogleSignInEvent>(_onGoogleSignIn);
    on<LogoutEvent>(_onLogout);
  }

  Future<void> _onGoogleSignIn(
      GoogleSignInEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        emit(AuthError("Google sign-in cancelled by user"));
        return;
      }

      final googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null) {
        emit(AuthError("Google sign-in failed: missing ID token"));
        return;
      }

      // Exchange Google ID token with Supabase
      final response = await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: googleAuth.idToken!,
      );

      if (response.session != null && response.user != null) {
        final user = response.user!;
        final email = user.email ?? "";

        final supabase = Supabase.instance.client;

        // Step 1: Check if profile already exists
        final existingProfile = await supabase
            .from('profiles')
            .select('email, role')
            .eq('email', email)
            .maybeSingle();

        // Step 2: Insert only if not found
        if (existingProfile == null) {
          await supabase.from('profiles').insert({
            'user_id': user.id,
            'email': email,
            'role': event.staffMember ? 'staff' : null, // set staff if checked
            'created_at': DateTime.now().toIso8601String(),
          });
        } else {
          // If profile exists and staffMember checked, update role
          if (event.staffMember && existingProfile['role'] != 'staff') {
            await supabase.from('profiles').update({
              'role': 'staff',
            }).eq('email', email);
          }
        }

        // Emit Authenticated with staffMember flag
        emit(Authenticated(
          userId: user.id,
          email: email,
          staffMember: event.staffMember,
        ));
      } else {
        emit(AuthError("Authentication failed: Supabase did not return a session"));
      }
    } on TimeoutException catch (_) {
      emit(AuthError("Request timed out. Please check your internet connection."));
    } on SocketException catch (_) {
      emit(AuthError("No internet connection. Please reconnect and try again."));
    } on PostgrestException catch (dbError) {
      emit(AuthError("Database error: ${dbError.message}"));
      print(dbError.toString());
    } on AuthException catch (authError) {
      emit(AuthError("Authentication error: ${authError.message}"));
      print(authError.toString());
    } catch (e) {
      emit(AuthError("Unexpected error occurred. Please try again later."));
    }
  }


  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    await Supabase.instance.client.auth.signOut();
    await _googleSignIn.signOut();
    emit(AuthLoggedOut());
  }
}
