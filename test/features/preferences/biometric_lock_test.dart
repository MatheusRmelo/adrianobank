import 'dart:async';

import 'package:adrianobank/features/preferences/data/local_authenticator.dart';
import 'package:adrianobank/features/preferences/domain/authenticator.dart';
import 'package:adrianobank/features/preferences/domain/preferences.dart';
import 'package:adrianobank/features/preferences/presentation/preferences_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

import 'package:adrianobank/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart' show Locale;

class _LocalAuth extends Mock implements LocalAuthentication {}

void main() {
  group('PreferencesCubit', () {
    late MemoryPreferences store;
    late FakeAuthenticator auth;

    PreferencesCubit build({bool lock = true, bool hide = false}) {
      store = MemoryPreferences(
        Preferences(biometricLock: lock, hideBalance: hide),
      );
      auth = FakeAuthenticator();
      final cubit = PreferencesCubit(store, auth);
      addTearDown(cubit.close);
      return cubit;
    }

    test('com bloqueio, sempre abre oculto', () {
      expect(build().state.hideBalance, isTrue);
      expect(build(lock: false).state.hideBalance, isFalse);
    });

    test('exibir exige autenticação', () async {
      final cubit = build();
      for (final result in [
        AuthResult.denied,
        AuthResult.unavailable,
        AuthResult.lockedOut,
      ]) {
        auth.result = result;
        expect(await cubit.toggleBalance(), result);
        expect(cubit.state.hideBalance, isTrue);
      }
      auth.result = AuthResult.success;
      await cubit.toggleBalance();
      expect(cubit.state.hideBalance, isFalse);
    });

    test('ocultar, ou exibir o que já está visível, é livre', () async {
      final cubit = build();
      await cubit.toggleBalance();
      await cubit.setHideBalance(hide: false);
      await cubit.setHideBalance(hide: true);
      expect(auth.calls, 1);
      expect(cubit.state.hideBalance, isTrue);
    });

    test('sem bloqueio não autentica', () async {
      final cubit = build(lock: false, hide: true);
      await cubit.toggleBalance();
      expect(auth.calls, 0);
      expect(cubit.state.hideBalance, isFalse);
    });

    test('ligar e desligar exigem autenticação', () async {
      for (final enabled in [true, false]) {
        final cubit = build(lock: !enabled);
        auth.result = AuthResult.denied;
        await cubit.setBiometricLock(enabled: enabled);
        expect(cubit.state.biometricLock, !enabled);
        auth.result = AuthResult.success;
        await cubit.setBiometricLock(enabled: enabled);
        expect(store.saved.biometricLock, enabled);
      }
    });

    test('sair do app oculta de novo, só com bloqueio', () async {
      final cubit = build();
      await cubit.toggleBalance();
      cubit.onBackground();
      expect(cubit.state.hideBalance, isTrue);

      final open = build(lock: false)..onBackground();
      expect(open.state.hideBalance, isFalse);
    });

    test('a própria autenticação não dispara o ocultar', () async {
      final cubit = build();
      await cubit.toggleBalance();
      auth.gate = Completer();
      final pending = cubit.setBiometricLock(enabled: false);
      cubit.onBackground();
      expect(cubit.state.hideBalance, isFalse);
      auth.gate!.complete(AuthResult.success);
      await pending;
    });

    test('toques repetidos abrem um só pedido', () async {
      final cubit = build();
      auth.gate = Completer();
      final both = Future.wait([cubit.toggleBalance(), cubit.toggleBalance()]);
      auth.gate!.complete(AuthResult.success);
      await both;
      expect(auth.calls, 1);
      expect(cubit.state.hideBalance, isFalse);
    });

    test('fechar durante a autenticação não emite', () async {
      final cubit = build();
      auth.gate = Completer();
      final pending = cubit.toggleBalance();
      await cubit.close();
      auth.gate!.complete(AuthResult.success);
      await pending;
      expect(cubit.state.hideBalance, isTrue);
    });
  });

  group('LocalAuthenticator', () {
    late _LocalAuth local;

    Future<AuthResult> run(Future<bool> Function() answer) {
      when(local.isDeviceSupported).thenAnswer((_) async => true);
      when(
        () => local.authenticate(
          localizedReason: any(named: 'localizedReason'),
          persistAcrossBackgrounding: true,
        ),
      ).thenAnswer((_) => answer());
      return LocalAuthenticator(
        local,
        () => lookupL10n(const Locale('pt')),
      ).authenticate(AuthPurpose.showValues);
    }

    setUp(() => local = _LocalAuth());

    test('aceita e recusa', () async {
      expect(await run(() async => true), AuthResult.success);
      expect(await run(() async => false), AuthResult.denied);
    });

    test('aparelho sem suporte', () async {
      when(local.isDeviceSupported).thenAnswer((_) async => false);
      expect(
        await LocalAuthenticator(
          local,
          () => lookupL10n(const Locale('pt')),
        ).authenticate(AuthPurpose.showValues),
        AuthResult.unavailable,
      );
    });

    for (final (code, result) in const [
      (LocalAuthExceptionCode.temporaryLockout, AuthResult.lockedOut),
      (LocalAuthExceptionCode.biometricLockout, AuthResult.lockedOut),
      (LocalAuthExceptionCode.noCredentialsSet, AuthResult.unavailable),
      (LocalAuthExceptionCode.userCanceled, AuthResult.denied),
      (LocalAuthExceptionCode.uiUnavailable, AuthResult.failed),
      (LocalAuthExceptionCode.deviceError, AuthResult.failed),
    ]) {
      test(code.name, () async {
        expect(
          await run(() async => throw LocalAuthException(code: code)),
          result,
        );
      });
    }

    test('erro inesperado mantém oculto', () async {
      expect(
        await run(() async => throw Exception('plugin')),
        AuthResult.failed,
      );
    });
  });
}
