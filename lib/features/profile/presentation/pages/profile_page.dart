import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_app/core/storage/pref_helper.dart';
import 'package:my_app/core/utils/users_info.dart';
import 'package:my_app/features/profile/presentation/repository/profile_repository.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../shared/presentation/widgets/app_navigation.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: ResponsiveLayout(
        mobile: _MobileProfile(),
        desktop: _DesktopProfile(),
      ),
    );
  }
}

class _MobileProfile extends StatelessWidget {
  const _MobileProfile();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {},
          ),
        ],
      ),
      body: const SingleChildScrollView(
        child: _ProfileContent(),
      ),
      bottomNavigationBar: const AppNavigation(),
    );
  }
}

class _DesktopProfile extends StatelessWidget {
  const _DesktopProfile();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 56,
        title: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/home'),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Image.asset(
                  'assets/images/logo1.png',
                  height: 20,
                  width: 20,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search',
                      prefixIcon: Icon(Icons.search, size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              const AppNavigation(isDesktop: true),
            ],
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          padding: const EdgeInsets.all(24),
          child: const SingleChildScrollView(
            child: _ProfileContent(),
          ),
        ),
      ),
    );
  }
}

class _ProfileContent extends StatefulWidget {
  const _ProfileContent();

  @override
  State<_ProfileContent> createState() => _ProfileContentState();
}

class _ProfileContentState extends State<_ProfileContent> {
  final ProfileRepository _profileRepository = ProfileRepository();

 Future<void> _showEditAboutDialog(BuildContext scaffoldContext) async {
  final controller = TextEditingController(
    text: UserSession().currentUser?.aboutMe ?? "",
  );

  showDialog(
    context: scaffoldContext,
    builder: (context) {
      bool isSaving = false;

      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Edit About"),
            content: TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Write something about yourself...",
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        final newAbout = controller.text.trim();
                        if (newAbout.isNotEmpty) {
                          try {
                            setState(() => isSaving = true);

                            // ✅ Update backend
                            await _profileRepository.updateAboutMe(newAbout);

                            // ✅ Update local UserSession
                            final current = UserSession().currentUser;
                            if (current != null) {
                              final updatedUser = UsersInfo(
                                email: current.email,
                                firstName: current.firstName,
                                middleName: current.middleName,
                                lastName: current.lastName,
                                suffix: current.suffix,
                                isEmailVerified: current.isEmailVerified,
                                profilePhoto: current.profilePhoto,
                                coverPhoto: current.coverPhoto,
                                headline: current.headline,
                                aboutMe: newAbout,
                                mobileNumber: current.mobileNumber,
                                birthDate: current.birthDate,
                                gender: current.gender,
                              );
                              UserSession().setUser(updatedUser);
                            }

                            // ✅ Save to cache
                            await PrefHelper.saveUserProfile(
                              email: current?.email ?? "",
                              firstName: current?.firstName ?? "",
                              middleName: current?.middleName,
                              lastName: current?.lastName ?? "",
                              suffix: current?.suffix,
                              isEmailVerified:
                                  current?.isEmailVerified ?? false,
                              profilePhoto: current?.profilePhoto,
                              coverPhoto: current?.coverPhoto,
                              headline: current?.headline,
                              aboutMe: newAbout,
                              mobileNumber: current?.mobileNumber,
                              birthDate: current?.birthDate,
                              gender: current?.gender,
                            );

                            if (scaffoldContext.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                const SnackBar(
                                  content: Text("About updated successfully!"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            if (scaffoldContext.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                SnackBar(
                                  content: Text("Failed to update: $e"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } finally {
                            if (context.mounted) {
                              setState(() => isSaving = false);
                            }
                          }
                        }
                      },
                child: isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Save"),
              ),
            ],
          );
        },
      );
    },
  );
}




  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeaderCard(),
        const SizedBox(height: 16),
        _buildAboutCard(context),
        const SizedBox(height: 16),
        _buildExperienceCard(),
        const SizedBox(height: 16),
        _buildEducationCard(),
        const SizedBox(height: 16),
        _buildSkillsCard(),
      ],
    );
  }

Widget _buildHeaderCard() {
  return Card(
    child: Column(
      children: [
        Container(
          height: 120,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0077B5), Color(0xFF004182)],
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: (UserSession()
                              .currentUser
                              ?.profilePhoto
                              ?.isNotEmpty ??
                          false)
                      ? NetworkImage(
                          UserSession().currentUser!.profilePhoto!,
                        )
                      : null,
                  child: (UserSession().currentUser?.profilePhoto?.isEmpty ??
                          true)
                      ? const Icon(Icons.person, size: 60)
                      : null,
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: UserSession(),
                  builder: (context, _) {
                    final fullName = UserSession().currentUser?.fullName ?? "";
                    return Text(
                      fullName.isNotEmpty ? fullName : "Your Name",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: UserSession(),
                  builder: (context, _) {
                    final headline =
                        UserSession().currentUser?.headline ?? "";
                    return Text(
                      headline.isNotEmpty
                          ? headline
                          : 'Add a headline to your profile',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'San Francisco Bay Area • 500+ connections',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}


  Widget _buildAboutCard(BuildContext context) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'About',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showEditAboutDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: UserSession(),
            builder: (context, _) {
              final aboutMe = UserSession().currentUser?.aboutMe ?? "";
              return Text(
                aboutMe.isNotEmpty
                    ? aboutMe
                    : "Tell people about yourself...",
                style: const TextStyle(fontSize: 14, height: 1.5),
              );
            },
          ),
        ],
      ),
    ),
  );
}



  Widget _buildExperienceCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Experience',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildExperienceItem(
              'Senior Software Engineer',
              'Tech Company',
              'Jan 2022 - Present • 2 yrs 8 mos',
              'San Francisco, CA',
              'Leading a team of 5 developers in building mobile applications using Flutter and React Native. Implemented CI/CD pipelines and improved app performance by 40%.',
            ),
            const Divider(height: 32),
            _buildExperienceItem(
              'Software Engineer',
              'Startup Inc.',
              'Jun 2020 - Dec 2021 • 1 yr 7 mos',
              'San Francisco, CA',
              'Developed full-stack web applications using React and Node.js. Built RESTful APIs and integrated third-party services.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExperienceItem(
    String title,
    String company,
    String duration,
    String location,
    String description,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Icon(Icons.business),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                company,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                duration,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                location,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEducationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Education',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.school),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'University of Technology',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Bachelor of Science in Computer Science',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '2016 - 2020',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Skills',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'Flutter',
                'Dart',
                'React',
                'JavaScript',
                'Node.js',
                'Python',
                'SQL',
                'Firebase',
                'Git',
                'Agile',
              ]
                  .map((skill) => Chip(
                        label: Text(skill),
                        backgroundColor: Colors.blue[50],
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}


