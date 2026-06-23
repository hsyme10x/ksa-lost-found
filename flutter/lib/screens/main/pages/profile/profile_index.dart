import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/widgets/snack_bar.dart';
import 'package:pingo/screens/main/pages/profile/change_password.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String studentId = '';
  String email = '';
  String name = '';
  String createdAt = '';
  String updatedAt = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      final result = await fetchData(
        method: 'GET',
        path: '/profile/info',
      );

      if (mounted) {
        setState(() {
          studentId = result['username'] ?? context.l10n.cannotLoad;
          name = result['name'] ?? context.l10n.cannotLoad;
          email = result['email'] ?? context.l10n.cannotLoad;
          createdAt = result['created_at'] ?? context.l10n.cannotLoad;
          updatedAt = result['updated_at'] ?? context.l10n.cannotLoad;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        AppSnackBar.showError(context, 'Error: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    if (isLoading) {
      return Center(child: CircularProgressIndicator( color: colors.primary ));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              // Center(child: AppTextTheme.pageTitle(context, context.l10n.profile)),

              // const SizedBox(height: 40),
              CircleAvatar(
                radius: 50,
                backgroundColor: colors.primary,
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
              const SizedBox(height: 20),
              
              Text(
                context.l10n.welcomeUser(name),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                email,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),

            Card(
              elevation: 0,
              color: colors.bgMain,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Column(
                children: [
                  _buildInfoTile(context, Icons.person_outline, context.l10n.name, name),
                  const Divider(height: 1),
                  _buildInfoTile(context, Icons.badge_outlined, context.l10n.studentId, studentId),
                  const Divider(height: 1),
                  _buildInfoTile(context, Icons.email_outlined, context.l10n.email, email),
                  const Divider(height: 1),
                  _buildInfoTile(context, Icons.access_time, context.l10n.infoCreatedAt, createdAt),
                  const Divider(height: 1),
                  _buildInfoTile(context, Icons.edit_calendar, context.l10n.infoUpdatedAt, updatedAt),
                ],
              ),
            ),
            
            // const SizedBox(height: 40),

            // SizedBox(
            //   width: double.infinity,
            //   child: ElevatedButton(
            //     onPressed: () {
            //       // TODO: 수정하기
            //     },
            //     style: AppButtonTheme.primaryBtn(context),
            //     child: Text(context.l10n.editProfile),
            //   ),
            // ),

            const SizedBox(height: 12),
          
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    backgroundColor: colors.bgMain,
                    builder: (context) => const ChangePasswordSheet(),
                  );
                },
                style: AppButtonTheme.primaryBtn(context),
                child: Text(context.l10n.changePassword),
              ),
            ),
            const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(BuildContext context, IconData icon, String title, String trailing) {
    final colors = context.myColors;

    return ListTile(
      leading: Icon(icon, color: colors.secondary, size: 20),
      title: Text(title, style: TextStyle(fontSize: 14, color: colors.textMuted)),
      trailing: SizedBox(
        width: 150,
        child: Text(
          trailing,
          textAlign: TextAlign.end,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}