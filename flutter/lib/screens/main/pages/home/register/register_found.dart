import 'package:flutter/material.dart';
import 'package:pingo/screens/main/pages/home/register/list.dart';
import 'package:pingo/screens/main/pages/home/register/add_item/multi_step_form.dart';
import 'package:pingo/theme/colors.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    return Stack(
      children: [
        const RegisterListPage(),

        Positioned(
          bottom: 20,
          right: 20,
          child: FloatingActionButton(
            backgroundColor: colors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            child: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MultiStepFormPage()),
              );
            },
          ),
        ),
      ],
    );
  }
}