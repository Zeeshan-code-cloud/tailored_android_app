import 'package:equatable/equatable.dart';


abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class GoogleSignInEvent extends AuthEvent {
  final bool staffMember;
  GoogleSignInEvent({this.staffMember = false});
}

class LogoutEvent extends AuthEvent {}
