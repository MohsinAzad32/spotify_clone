import 'package:client_side/core/theme/app_pallate.dart';
import 'package:client_side/core/utils.dart';
import 'package:client_side/core/widgets/loader.dart';
import 'package:client_side/features/auth/view/pages/signup_page.dart';
import 'package:client_side/features/auth/view/widgets/auth_gradient_button.dart';
import 'package:client_side/core/widgets/custom_field.dart';
import 'package:client_side/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:client_side/features/home/view/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LogninPage extends ConsumerStatefulWidget {
  static route() => MaterialPageRoute(builder: (context) => LogninPage());
  const LogninPage({super.key});

  @override
  ConsumerState<LogninPage> createState() => _LogninPageState();
}

class _LogninPageState extends ConsumerState<LogninPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final val = ref.watch(
      authViewmodelProvider.select((val) => val?.isLoading == true),
    );
    ref.listen(authViewmodelProvider, (_, next) {
      next?.when(
        data: (data) {
          Navigator.pushAndRemoveUntil(
            context,
            HomePage.route(),
            (route) => false,
          );
        },
        error: (err, st) {
          showSnackBar(context, message: err.toString());
        },
        loading: () {},
      );
    });
    return Scaffold(
      appBar: AppBar(),
      body: val
          ? Loader()
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: formKey,
                child: Column(
                  spacing: 15,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Sign In.',
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 30),
                    CustomField(controller: emailController, hintText: 'Email'),
                    CustomField(
                      obSecureText: true,
                      controller: passwordController,
                      hintText: 'Password',
                    ),
                    AuthGradientButton(
                      label: 'Sign in',
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          await ref
                              .read(authViewmodelProvider.notifier)
                              .loginUser(
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                              );
                        }
                      },
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, SignupPage.route());
                      },
                      child: RichText(
                        text: TextSpan(
                          text: 'Don\'t have an account? ',
                          style: Theme.of(context).textTheme.titleMedium,
                          children: [
                            TextSpan(
                              text: 'Sign Up',
                              style: Theme.of(context).textTheme.titleMedium!
                                  .copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Pallete.gradient2,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
