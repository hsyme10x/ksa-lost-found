import 'package:flutter/material.dart';
import 'package:pingo/screens/main/pages/home/publish/list.dart';
import 'package:pingo/screens/main/pages/home/publish/add_item/multi_step_form.dart';
import 'package:pingo/theme/colors.dart';

class PublishPage extends StatefulWidget {
  const PublishPage({super.key});

  @override
  State<PublishPage> createState() => _PublishPageState();
}

class _PublishPageState extends State<PublishPage> {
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