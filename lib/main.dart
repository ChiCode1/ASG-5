import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // SharedPreferences keys for the saved profile state
  static const _themePreferenceKey = 'isDarkMode';
  static const _profileNameKey = 'profileName';
  static const _profileRoleKey = 'profileRole';
  static const _profileImagePathKey = 'profileImagePath';
  static const _profileEmailKey = 'profileEmail';
  static const _profilePhoneKey = 'profilePhone';

  bool _isDarkMode = false;
  bool _isLoadingPreference = true;

  ProfileData _profileData = const ProfileData(
    name: 'Malachi Walton',
    role: 'Software and New Technology Manager',
    email: 'malachi.walton@example.com',
    phone: '+1 (918) 555-1234',
    imagePath: '',
  );

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool(_themePreferenceKey);
    final savedName = prefs.getString(_profileNameKey);
    final savedRole = prefs.getString(_profileRoleKey);
    final savedImagePath = prefs.getString(_profileImagePathKey);
    final savedEmail = prefs.getString(_profileEmailKey);
    final savedPhone = prefs.getString(_profilePhoneKey);
    if (!mounted) {
      return;
    }
    setState(() {
      // Restore the last saved profile values if they exist
      _isDarkMode = saved ?? false;
      _profileData = ProfileData(
        name: savedName ?? _profileData.name,
        role: savedRole ?? _profileData.role,
        email: savedEmail ?? _profileData.email,
        phone: savedPhone ?? _profileData.phone,
        imagePath: savedImagePath ?? _profileData.imagePath,
      );
      _isLoadingPreference = false;
    });
  }

  Future<void> _toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    await prefs.setBool(_themePreferenceKey, _isDarkMode);
  }

  void _updateProfile(ProfileData newData) {
    setState(() {
      _profileData = newData;
    });
    _saveProfileData(newData);
  }

  Future<void> _saveProfileData(ProfileData profileData) async {
    final prefs = await SharedPreferences.getInstance();
    // Persist the profile so edits persist across app restarts
    await prefs.setString(_profileNameKey, profileData.name);
    await prefs.setString(_profileRoleKey, profileData.role);
    await prefs.setString(_profileEmailKey, profileData.email);
    await prefs.setString(_profilePhoneKey, profileData.phone);
    await prefs.setString(_profileImagePathKey, profileData.imagePath);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingPreference) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Assignment 5',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueGrey,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(
        isDarkMode: _isDarkMode,
        toggleTheme: _toggleTheme,
        profileData: _profileData,
        onProfileUpdated: _updateProfile,
      ),
    );
  }
}

class ProfileData {
  final String name;
  final String role;
  final String email;
  final String phone;
  final String imagePath;

  const ProfileData({
    required this.name,
    required this.role,
    required this.email,
    required this.phone,
    required this.imagePath,
  });

  ProfileData copyWith({
    String? name,
    String? role,
    String? email,
    String? phone,
    String? imagePath,
  }) {
    return ProfileData(
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

class HomeScreen extends StatelessWidget {
  final bool isDarkMode;
  final Future<void> Function() toggleTheme;
  final ProfileData profileData;
  final ValueChanged<ProfileData> onProfileUpdated;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.toggleTheme,
    required this.profileData,
    required this.onProfileUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome'),
        actions: [
          IconButton(
            tooltip: isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: toggleTheme,
            icon: Icon(isDarkMode ? Icons.wb_sunny : Icons.nightlight_round),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Welcome to My Profile App',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(profileData: profileData),
                  ),
                );
              },
              icon: const Icon(Icons.person),
              label: const Text('View Profile'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditProfileScreen(
                      currentData: profileData,
                      onSave: onProfileUpdated,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profile'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(
                      isDarkMode: isDarkMode,
                      toggleTheme: toggleTheme,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.settings),
              label: const Text('Settings'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ContactInfoScreen(profileData: profileData),
                  ),
                );
              },
              icon: const Icon(Icons.contact_mail),
              label: const Text('Contact Info'),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final ProfileData profileData;

  const ProfileScreen({super.key, required this.profileData});

  @override
  Widget build(BuildContext context) {
    // Use the picked image when available; otherwise show the default avatar.
    final imageFile = File(profileData.imagePath);
    final hasCustomImage =
        profileData.imagePath.trim().isNotEmpty && imageFile.existsSync();

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 58,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                backgroundImage: hasCustomImage ? FileImage(imageFile) : null,
                child: hasCustomImage
                    ? null
                    : Icon(
                        Icons.person,
                        size: 58,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
              ),
              const SizedBox(height: 20),
              Text(
                profileData.name,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                profileData.role,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final ProfileData currentData;
  final ValueChanged<ProfileData> onSave;

  const EditProfileScreen({
    super.key,
    required this.currentData,
    required this.onSave,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  String _imagePath = '';
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentData.name);
    _roleController = TextEditingController(text: widget.currentData.role);
    _emailController = TextEditingController(text: widget.currentData.email);
    _phoneController = TextEditingController(text: widget.currentData.phone);
    _imagePath = widget.currentData.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    // Gallery picking keeps the example simple and works well in the simulator.
    final selected = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (selected == null) {
      return;
    }

    setState(() {
      _imagePath = selected.path;
    });
  }

  void _clearImage() {
    setState(() {
      _imagePath = '';
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    widget.onSave(
      widget.currentData.copyWith(
        name: _nameController.text.trim(),
        role: _roleController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        imagePath: _imagePath,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A scrollable form prevents the keyboard from causing overflow.
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _roleController,
                  decoration: const InputDecoration(labelText: 'Role'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a role';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration:
                      const InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Choose Profile Photo'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: _clearImage,
                      child: const Text('Remove'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _imagePath.isEmpty
                        ? 'Using default profile image'
                        : 'Photo selected',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Save Profile'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final bool isDarkMode;
  final Future<void> Function() toggleTheme;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.toggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            subtitle: const Text('Theme preference is saved locally.'),
            value: isDarkMode,
            onChanged: (_) => toggleTheme(),
          ),
        ],
      ),
    );
  }
}

class ContactInfoScreen extends StatelessWidget {
  final ProfileData profileData;

  const ContactInfoScreen({super.key, required this.profileData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Info')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${profileData.email}'),
            const SizedBox(height: 8),
            Text('Phone: ${profileData.phone}'),
            const SizedBox(height: 8),
            Text('Location: Tulsa, OK'),
          ],
        ),
      ),
    );
  }
}
