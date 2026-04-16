import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_up_with_email.dart';
import '../../domain/usecases/sign_out.dart';

// Events
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class CheckAuthEvent extends AuthEvent {}

class SignInWithEmailEvent extends AuthEvent {
  final String email;
  final String password;
  SignInWithEmailEvent(this.email, this.password);
  @override
  List<Object?> get props => [email, password];
}

class SignInWithGoogleEvent extends AuthEvent {}

class SignUpWithEmailEvent extends AuthEvent {
  final String email;
  final String password;
  final String displayName;
  SignUpWithEmailEvent(this.email, this.password, this.displayName);
  @override
  List<Object?> get props => [email, password, displayName];
}

class SignOutEvent extends AuthEvent {}

class ContinueAsGuestEvent extends AuthEvent {}

// States
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final UserEntity user;
  Authenticated(this.user);
  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {}

class GuestMode extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithEmail signInWithEmail;
  final SignInWithGoogle signInWithGoogle;
  final SignUpWithEmail signUpWithEmail;
  final SignOut signOut;
  final FirebaseAuth firebaseAuth;

  AuthBloc({
    required this.signInWithEmail,
    required this.signInWithGoogle,
    required this.signUpWithEmail,
    required this.signOut,
    required this.firebaseAuth,
  }) : super(AuthInitial()) {
    on<CheckAuthEvent>(_onCheck);
    on<SignInWithEmailEvent>(_onSignInEmail);
    on<SignInWithGoogleEvent>(_onSignInGoogle);
    on<SignUpWithEmailEvent>(_onSignUp);
    on<SignOutEvent>(_onSignOut);
    on<ContinueAsGuestEvent>(_onGuest);
  }

  void _onCheck(CheckAuthEvent event, Emitter<AuthState> emit) {
    final user = firebaseAuth.currentUser;
    if (user != null) {
      emit(Authenticated(UserEntity(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? 'User',
        photoUrl: user.photoURL,
        createdAt: user.metadata.creationTime ?? DateTime.now(),
      )));
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> _onSignInEmail(
      SignInWithEmailEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await signInWithEmail(event.email, event.password);
    result.fold(
      (failure) => emit(AuthError(_friendlyError(failure.message))),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onSignInGoogle(
      SignInWithGoogleEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await signInWithGoogle();
    result.fold(
      (failure) => emit(AuthError(_friendlyError(failure.message))),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onSignUp(
      SignUpWithEmailEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result =
        await signUpWithEmail(event.email, event.password, event.displayName);
    result.fold(
      (failure) => emit(AuthError(_friendlyError(failure.message))),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onSignOut(
      SignOutEvent event, Emitter<AuthState> emit) async {
    await signOut();
    emit(Unauthenticated());
  }

  void _onGuest(ContinueAsGuestEvent event, Emitter<AuthState> emit) {
    emit(GuestMode());
  }

  String _friendlyError(String raw) {
    if (raw.contains('user-not-found')) return 'No account found with this email';
    if (raw.contains('wrong-password')) return 'Incorrect password';
    if (raw.contains('email-already-in-use')) return 'Email already registered';
    if (raw.contains('weak-password')) return 'Password is too weak';
    if (raw.contains('invalid-email')) return 'Invalid email address';
    if (raw.contains('network-request-failed')) return 'No internet connection';
    return 'Authentication failed. Please try again.';
  }
}
