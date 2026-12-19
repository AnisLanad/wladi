import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/errors/failure.dart';
import '../../../../firebase_options.dart';
import '../../domain/social_sign_in.dart';

/// Connexion Google via Firebase Authentication (projet `laajouzi-c3faa`).
///
/// - Web : fenêtre Google ouverte par Firebase (`signInWithPopup`).
/// - Android / iOS : sélecteur de compte natif (`google_sign_in`), dont le
///   jeton est échangé contre une session Firebase.
///
/// Firebase ne sert qu'à prouver l'identité : une fois le jeton obtenu, la
/// session Firebase / Google est fermée (la session de l'app est celle de
/// l'API), ce qui redonne le choix du compte à la connexion suivante.
class FirebaseSocialSignIn implements SocialSignIn {
  static const _failed = 'La connexion avec Google a échoué. Réessayez.';
  static const _unavailable =
      "La connexion avec Google n'est pas disponible sur cet appareil.";

  /// Codes Firebase (web) d'une fenêtre fermée ou d'une demande abandonnée.
  static const _cancelCodes = {
    'popup-closed-by-user',
    'cancelled-popup-request',
    'user-cancelled',
    'web-context-cancelled',
    'web-context-canceled',
    'canceled',
  };

  bool _googleReady = false;

  Future<FirebaseAuth> _auth() async {
    // Sans effet si Firebase est déjà initialisé (notifications push).
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return FirebaseAuth.instance;
  }

  Future<void> _ensureGoogle() async {
    if (_googleReady) return;
    await GoogleSignIn.instance.initialize(
      // Android : le client web (`serverClientId`) est lu dans
      // `google-services.json`. iOS : client OAuth de l'app.
      clientId: defaultTargetPlatform == TargetPlatform.iOS
          ? DefaultFirebaseOptions.ios.iosClientId
          : null,
    );
    _googleReady = true;
  }

  @override
  Future<void> prepare() async {
    try {
      await _auth();
      if (!kIsWeb) await _ensureGoogle();
    } catch (error) {
      // L'erreur sera remontée à l'utilisateur au clic sur le bouton.
      debugPrint('Préparation de la connexion Google impossible : $error');
    }
  }

  @override
  Future<String?> googleIdToken() async {
    FirebaseAuth? auth;
    try {
      auth = await _auth();
      final credential = kIsWeb
          ? await _signInWithPopup(auth)
          : await _signInWithNativeAccount(auth);
      final token = await credential.user?.getIdToken();
      if (token == null) throw const UnknownFailure(_failed);
      return token;
    } on Failure {
      rethrow;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      debugPrint('Connexion Google refusée : $error');
      throw UnknownFailure(switch (error.code) {
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError ||
        GoogleSignInExceptionCode.uiUnavailable => _unavailable,
        _ => _failed,
      });
    } on FirebaseAuthException catch (error) {
      if (_cancelCodes.contains(error.code)) return null;
      debugPrint('Connexion Google refusée par Firebase : ${error.code}');
      throw switch (error.code) {
        'network-request-failed' => const NetworkFailure(),
        'popup-blocked' => const UnknownFailure(
          'Autorisez les fenêtres pop-up pour vous connecter avec Google.',
        ),
        _ => const UnknownFailure(_failed),
      };
    } catch (error) {
      debugPrint('Connexion Google impossible : $error');
      throw const UnknownFailure(_failed);
    } finally {
      await _closeProviderSession(auth);
    }
  }

  Future<UserCredential> _signInWithPopup(FirebaseAuth auth) =>
      auth.signInWithPopup(
        GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
      );

  Future<UserCredential> _signInWithNativeAccount(FirebaseAuth auth) async {
    await _ensureGoogle();
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) throw const UnknownFailure(_failed);
    return auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  Future<void> _closeProviderSession(FirebaseAuth? auth) async {
    try {
      await auth?.signOut();
      if (!kIsWeb && _googleReady) await GoogleSignIn.instance.signOut();
    } catch (error) {
      debugPrint('Fermeture de la session Google impossible : $error');
    }
  }
}

final socialSignInProvider = Provider<SocialSignIn>(
  (ref) => FirebaseSocialSignIn(),
);
