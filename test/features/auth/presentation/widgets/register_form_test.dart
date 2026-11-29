import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sokna/core/strings/messages.dart';
import 'package:sokna/features/auth/presentation/blocs/register/register_bloc.dart';
import 'package:sokna/features/auth/presentation/widgets/register_form.dart';

class MockRegisterBloc extends Bloc<RegisterEvent, RegisterState>
    implements RegisterBloc {
  MockRegisterBloc() : super(RegisterInitialState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('registration requires an avatar and offers camera or gallery', (
    tester,
  ) async {
    final registerBloc = MockRegisterBloc();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<RegisterBloc>.value(
            value: registerBloc,
            child: const SingleChildScrollView(child: RegisterForm()),
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text(AUTH_REGISTER_BUTTON));
    await tester.tap(find.text(AUTH_REGISTER_BUTTON));
    await tester.pumpAndSettle();

    expect(find.text(AUTH_AVATAR_REQUIRED_MESSAGE), findsOneWidget);

    await tester.ensureVisible(find.text(AUTH_AVATAR_ADD));
    await tester.tap(find.text(AUTH_AVATAR_ADD));
    await tester.pumpAndSettle();

    expect(find.text(PROFILE_AVATAR_TAKE_PHOTO), findsOneWidget);
    expect(find.text(PROFILE_AVATAR_CHOOSE_GALLERY), findsOneWidget);

    await registerBloc.close();
  });
}
