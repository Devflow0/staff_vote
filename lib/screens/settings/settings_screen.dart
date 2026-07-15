import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/voting_period.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import 'widgets/video_trimmer_modal.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final employee = ref.watch(currentEmployeeProvider);
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.pop(),
              )
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          130, // extra bottom clearance for floating taskbar
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── SECTION 1: ACCOUNT & PROFILE ─────────────────────────────
                _CupertinoSection(
                  title: 'Account',
                  icon: Icons.person_rounded,
                  iconColor: const Color(0xFF5856D6), // Apple Purple
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: AppColors.gold,
                        backgroundImage: employee.valueOrNull?.photoUrl != null
                            ? NetworkImage(employee.valueOrNull!.photoUrl!)
                            : null,
                        child: employee.valueOrNull?.photoUrl == null
                            ? Text(
                                (employee.valueOrNull?.name.isNotEmpty == true
                                        ? employee.valueOrNull!.name[0]
                                        : '?')
                                    .toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              employee.valueOrNull?.name ?? 'Teammate',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              employee.valueOrNull?.email ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                color: isLight
                                    ? Colors.black54
                                    : Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        color: const Color(0xFFFF3B30).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        onPressed: () async {
                          await ref.read(authServiceProvider).signOut();
                          if (context.mounted) context.go('/');
                        },
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.logout_rounded,
                                size: 18, color: Color(0xFFFF3B30)),
                            SizedBox(width: 6),
                            Text(
                              'Log out',
                              style: TextStyle(
                                color: Color(0xFFFF3B30),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── SECTION 2: APPEARANCE ─────────────────────────────────────
                _CupertinoSection(
                  title: 'Appearance',
                  icon: Icons.palette_rounded,
                  iconColor: const Color(0xFF007AFF), // Apple Blue
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Choose how the app interface looks on your personal device.',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode_rounded, size: 18),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_rounded, size: 18),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(Icons.settings_system_daydream_rounded,
                                  size: 18),
                            ),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (set) {
                            ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(set.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── ADMIN CONTROL CENTER ──────────────────────────────────────
                isAdmin.when(
                  loading: () =>
                      const Center(child: CupertinoActivityIndicator()),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (admin) {
                    if (!admin) return const SizedBox.shrink();
                    return const _AdminSection();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Admin Section with Apple StandBy inspired modules & full-screen slideshow rotation items.
class _AdminSection extends ConsumerStatefulWidget {
  const _AdminSection();

  @override
  ConsumerState<_AdminSection> createState() => _AdminSectionState();
}

class _AdminSectionState extends ConsumerState<_AdminSection> {
  final _periodIdCtrl = TextEditingController(text: '2026-07');

  // Announcement fields
  final _announcementTitleCtrl =
      TextEditingController(text: 'IMPORTANT NOTICE');
  final _announcementTextCtrl = TextEditingController();
  String _announcementTheme = 'neon_orange';

  // Birthday fields
  final _bdayNameCtrl = TextEditingController();
  final _bdayDeptCtrl = TextEditingController();
  final _awardMonthYearCtrl = TextEditingController();
  final _bdayMsgCtrl = TextEditingController(
      text: 'Wishing you a fantastic birthday and another wonderful year!');
  String _bdayLayout = 'dual_pane';
  String _bdayEffect = 'confetti';
  String _celebrationType = 'birthday';

  // Upcoming Event fields
  final _eventTitleCtrl =
      TextEditingController(text: 'Quarterly Town Hall & Product Roadmap');
  final _eventDateCtrl = TextEditingController(text: 'Friday, Aug 15');
  final _eventTimeCtrl = TextEditingController(text: '2:00 PM - 3:30 PM');
  final _eventLocationCtrl =
      TextEditingController(text: 'Main Conference Hall A');
  String _eventCategory = 'presentation';

  // Clock & Weather fields
  final _weatherCityCtrl = TextEditingController(text: 'OFFICE HQ');
  final _weatherTempCtrl = TextEditingController(text: '24°C');
  String _weatherCondition = 'Sunny';

  // Gallery Showcase fields
  final _galleryTitleCtrl =
      TextEditingController(text: 'Team Highlights & Memories');
  final List<String> _galleryPickedUrls = [];
  final List<String> _galleryPickedCaptions = [];
  final List<bool> _galleryPickedIsVideo = [];

  // Department & Employee Directory fields
  final _deptNameCtrl = TextEditingController();
  final _dirEmpNameCtrl = TextEditingController();
  final _dirEmpEmailCtrl = TextEditingController();
  String? _dirSelectedDept;

  bool _uploading = false;
  bool _savingSlide = false;
  String? _statusMsg;

  @override
  void dispose() {
    _periodIdCtrl.dispose();
    _announcementTitleCtrl.dispose();
    _announcementTextCtrl.dispose();
    _bdayNameCtrl.dispose();
    _bdayDeptCtrl.dispose();
    _awardMonthYearCtrl.dispose();
    _bdayMsgCtrl.dispose();
    _eventTitleCtrl.dispose();
    _eventDateCtrl.dispose();
    _eventTimeCtrl.dispose();
    _eventLocationCtrl.dispose();
    _weatherCityCtrl.dispose();
    _weatherTempCtrl.dispose();
    _galleryTitleCtrl.dispose();
    _deptNameCtrl.dispose();
    _dirEmpNameCtrl.dispose();
    _dirEmpEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _addDepartment() async {
    final name = _deptNameCtrl.text.trim();
    if (name.isEmpty) return;
    try {
      await FirebaseFirestore.instance.collection('departments').doc(name).set({
        'name': name,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _deptNameCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added department: $name')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding department: $e')),
        );
      }
    }
  }

  Future<void> _removeDepartment(String name) async {
    await FirebaseFirestore.instance.collection('departments').doc(name).delete();
  }

  Future<void> _addDirectoryEmployee() async {
    final name = _dirEmpNameCtrl.text.trim();
    final email = _dirEmpEmailCtrl.text.trim().toLowerCase();
    final dept = _dirSelectedDept ?? '';

    if (name.isEmpty || dept.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide at least a name and select a department.')),
      );
      return;
    }

    setState(() => _savingSlide = true);
    try {
      final docId = email.isNotEmpty ? email : 'emp_${DateTime.now().millisecondsSinceEpoch}';

      if (email.isNotEmpty) {
        await FirebaseFirestore.instance.collection('employeeAllowlist').doc(email).set({
          'name': name,
          'department': dept,
          'email': email,
          'employeeId': docId,
        }, SetOptions(merge: true));
      }

      await FirebaseFirestore.instance.collection('employees').doc(docId).set({
        'name': name,
        'department': dept,
        if (email.isNotEmpty) 'email': email,
      }, SetOptions(merge: true));

      try {
        final metaSnap = await FirebaseFirestore.instance.collection('meta').doc('currentPeriod').get();
        final currentPid = metaSnap.data()?['periodId']?.toString();
        if (currentPid != null && currentPid.isNotEmpty) {
          await FirebaseFirestore.instance.collection('votingPeriods').doc(currentPid).set({
            'nomineeIds': FieldValue.arrayUnion([docId]),
          }, SetOptions(merge: true));
        }
      } catch (_) {}

      _dirEmpNameCtrl.clear();
      _dirEmpEmailCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added $name ($dept) to directory & active ballot!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding employee: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingSlide = false);
    }
  }

  Future<void> _startNewPeriod() async {
    final pid = _periodIdCtrl.text.trim();
    if (pid.isEmpty) return;

    setState(() => _statusMsg = 'Starting voting period $pid...');
    try {
      final employeesSnap =
          await FirebaseFirestore.instance.collection('employees').get();
      final allIds = employeesSnap.docs.map((d) => d.id).toList();

      await FirebaseFirestore.instance.collection('votingPeriods').doc(pid).set({
        'status': VotingStatus.active.name,
        'nomineeIds': allIds,
        'startAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await FirebaseFirestore.instance.collection('meta').doc('currentPeriod').set({
        'periodId': pid,
      });

      setState(() => _statusMsg = 'Started voting period: $pid!');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Started voting period: $pid')),
        );
      }
    } catch (e) {
      setState(() => _statusMsg = 'Error starting period: $e');
    }
  }

  Future<void> _changeStatus(String periodId, VotingStatus status) async {
    await FirebaseFirestore.instance
        .collection('votingPeriods')
        .doc(periodId)
        .set({'status': status.name}, SetOptions(merge: true));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Updated voting status to ${status.name.toUpperCase()}')),
      );
    }
  }

  Future<void> _syncAllStaffToActiveBallot(String periodId) async {
    setState(() => _statusMsg = 'Syncing staff directory to active ballot...');
    try {
      final employeesSnap =
          await FirebaseFirestore.instance.collection('employees').get();
      final allIds = employeesSnap.docs.map((d) => d.id).toList();

      await FirebaseFirestore.instance
          .collection('votingPeriods')
          .doc(periodId)
          .set({'nomineeIds': allIds}, SetOptions(merge: true));

      setState(() => _statusMsg = 'Synced ${allIds.length} staff member(s) to active ballot!');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Synced ${allIds.length} directory staff member(s) to active voting ballot!'),
          ),
        );
      }
    } catch (e) {
      setState(() => _statusMsg = 'Error syncing staff to ballot: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error syncing staff to ballot: $e')),
        );
      }
    }
  }

  // ── SLIDESHOW ROTATION CREATION METHODS ────────────────────────────────────

  Future<void> _uploadSlideImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickMedia();
    if (picked == null) return;

    File fileToUpload = File(picked.path);
    final isVideo = picked.path.toLowerCase().endsWith('.mp4') ||
        picked.path.toLowerCase().endsWith('.mov') ||
        picked.mimeType?.startsWith('video') == true;

    if (isVideo) {
      if (!mounted) return;
      final trimmedFile = await showDialog<File?>(
        context: context,
        barrierDismissible: false,
        builder: (context) => VideoTrimmerModal(file: fileToUpload),
      );
      if (trimmedFile == null) return;
      fileToUpload = trimmedFile;
    }

    setState(() {
      _uploading = true;
      _statusMsg = isVideo ? 'Uploading trimmed video slide...' : 'Uploading photo slide...';
    });

    try {
      final ext = isVideo ? 'mp4' : 'jpg';
      final fileName =
          'slides/${DateTime.now().millisecondsSinceEpoch}_slide.$ext';
      final ref = FirebaseStorage.instance.ref().child(fileName);

      if (kIsWeb) {
        await ref.putData(await fileToUpload.readAsBytes());
      } else {
        await ref.putFile(fileToUpload);
      }

      final url = await ref.getDownloadURL();
      await FirebaseFirestore.instance.collection('slideshow').add({
        'type': 'image',
        'imageUrl': url,
        'caption': isVideo ? 'Video Slide (Max 10s)' : 'Photo Slide',
        'isVideo': isVideo,
        'order': DateTime.now().millisecondsSinceEpoch,
        'enabled': true,
        'static': false,
      });

      setState(() => _statusMsg = isVideo ? 'Video slide added to slideshow!' : 'Photo slide added to slideshow!');
    } catch (e) {
      setState(() => _statusMsg = 'Error uploading slide: $e');
    } finally {
      setState(() => _uploading = false);
    }
  }

  Future<void> _addAnnouncementSlide() async {
    final text = _announcementTextCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter announcement text.')),
      );
      return;
    }

    setState(() => _savingSlide = true);
    try {
      await FirebaseFirestore.instance.collection('slideshow').add({
        'type': 'announcement',
        'title': _announcementTitleCtrl.text.trim().isEmpty
            ? 'IMPORTANT NOTICE'
            : _announcementTitleCtrl.text.trim(),
        'text': text,
        'themeStyle': _announcementTheme,
        'order': DateTime.now().millisecondsSinceEpoch,
        'enabled': true,
        'static': false,
      });

      _announcementTextCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Full-Screen Announcement added to slideshow!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding announcement: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingSlide = false);
    }
  }

  Future<void> _addBirthdaySlide() async {
    final name = _bdayNameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter the name of the birthday person.')),
      );
      return;
    }

    // Pick optional photo or video
    String photoUrl = '';
    bool isVideo = false;
    final picker = ImagePicker();
    final pickChoice = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Birthday Photo or Video'),
        content: const Text(
            'Would you like to pick a photo or short video (max 10s) for this birthday celebration?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No Media (Use Cake Icon)')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Pick Photo/Video')),
        ],
      ),
    );

    if (pickChoice == true) {
      final picked = await picker.pickMedia();
      if (picked != null) {
        File fileToUpload = File(picked.path);
        isVideo = picked.path.toLowerCase().endsWith('.mp4') ||
            picked.path.toLowerCase().endsWith('.mov') ||
            picked.mimeType?.startsWith('video') == true;

        if (isVideo) {
          if (!mounted) return;
          final trimmedFile = await showDialog<File?>(
            context: context,
            barrierDismissible: false,
            builder: (context) => VideoTrimmerModal(file: fileToUpload),
          );
          if (trimmedFile == null) return;
          fileToUpload = trimmedFile;
        }

        setState(() => _statusMsg = isVideo ? 'Uploading birthday video...' : 'Uploading birthday photo...');
        try {
          final ext = isVideo ? 'mp4' : 'jpg';
          final fileName =
              'birthdays/${DateTime.now().millisecondsSinceEpoch}_bday.$ext';
          final ref = FirebaseStorage.instance.ref().child(fileName);
          if (kIsWeb) {
            await ref.putData(await fileToUpload.readAsBytes());
          } else {
            await ref.putFile(fileToUpload);
          }
          photoUrl = await ref.getDownloadURL();
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error uploading media: $e')),
            );
          }
        }
      }
    }

    setState(() => _savingSlide = true);
    try {
      await FirebaseFirestore.instance.collection('slideshow').add({
        'type': 'birthday',
        'celebrationType': _celebrationType,
        'awardMonthYear': _celebrationType == 'staff_of_month'
            ? _awardMonthYearCtrl.text.trim()
            : '',
        'employeeName': name,
        'department': _bdayDeptCtrl.text.trim(),
        'photoUrl': photoUrl,
        'isVideo': isVideo,
        'message': _bdayMsgCtrl.text.trim().isEmpty
            ? (_celebrationType == 'staff_of_month'
                ? 'Congratulations on being named Staff of the Month! Thank you for your incredible dedication and hard work!'
                : 'Wishing you a fantastic birthday and another wonderful year!')
            : _bdayMsgCtrl.text.trim(),
        'layoutPreset': _bdayLayout,
        'effect': _bdayEffect,
        'order': DateTime.now().millisecondsSinceEpoch,
        'enabled': true,
        'static': false,
      });

      _bdayNameCtrl.clear();
      _bdayDeptCtrl.clear();
      _awardMonthYearCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Full-Screen Celebration Slide added to slideshow!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding birthday: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingSlide = false);
    }
  }

  Future<void> _addUpcomingSlide() async {
    final title = _eventTitleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an event title.')),
      );
      return;
    }

    setState(() => _savingSlide = true);
    try {
      await FirebaseFirestore.instance.collection('slideshow').add({
        'type': 'upcoming',
        'title': title,
        'eventDate': _eventDateCtrl.text.trim().isEmpty ? 'Friday, Aug 15' : _eventDateCtrl.text.trim(),
        'eventTime': _eventTimeCtrl.text.trim().isEmpty ? '2:00 PM - 3:30 PM' : _eventTimeCtrl.text.trim(),
        'eventLocation': _eventLocationCtrl.text.trim().isEmpty ? 'Main Hall A' : _eventLocationCtrl.text.trim(),
        'eventCategory': _eventCategory,
        'text': _announcementTextCtrl.text.trim(), // optional details text
        'order': DateTime.now().millisecondsSinceEpoch,
        'enabled': true,
        'static': false,
      });

      _eventTitleCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upcoming Event Slide added to slideshow!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding event slide: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingSlide = false);
    }
  }

  Future<void> _addClockWeatherSlide() async {
    setState(() => _savingSlide = true);
    try {
      await FirebaseFirestore.instance.collection('slideshow').add({
        'type': 'clock_weather',
        'weatherCity': _weatherCityCtrl.text.trim().isEmpty ? 'OFFICE HQ' : _weatherCityCtrl.text.trim(),
        'weatherTemp': _weatherTempCtrl.text.trim().isEmpty ? '24°C' : _weatherTempCtrl.text.trim(),
        'weatherCondition': _weatherCondition,
        'order': DateTime.now().millisecondsSinceEpoch,
        'enabled': true,
        'static': false,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clock & Weather Slide added to slideshow!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding clock/weather slide: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingSlide = false);
    }
  }

  Future<void> _pickAndAddGalleryMedia() async {
    final picker = ImagePicker();
    final picked = await picker.pickMedia();
    if (picked == null) return;

    File fileToUpload = File(picked.path);
    final isVideo = picked.path.toLowerCase().endsWith('.mp4') ||
        picked.path.toLowerCase().endsWith('.mov') ||
        picked.mimeType?.startsWith('video') == true;

    if (isVideo) {
      if (!mounted) return;
      final trimmedFile = await showDialog<File?>(
        context: context,
        barrierDismissible: false,
        builder: (context) => VideoTrimmerModal(file: fileToUpload),
      );
      if (trimmedFile == null) return;
      fileToUpload = trimmedFile;
    }

    setState(() {
      _uploading = true;
      _statusMsg = 'Uploading gallery item (${_galleryPickedUrls.length + 1}/4)...';
    });

    try {
      final ext = isVideo ? 'mp4' : 'jpg';
      final fileName = 'gallery/${DateTime.now().millisecondsSinceEpoch}_item.$ext';
      final ref = FirebaseStorage.instance.ref().child(fileName);

      if (kIsWeb) {
        await ref.putData(await fileToUpload.readAsBytes());
      } else {
        await ref.putFile(fileToUpload);
      }

      final url = await ref.getDownloadURL();
      setState(() {
        _galleryPickedUrls.add(url);
        _galleryPickedCaptions.add(isVideo ? 'Video Clip' : 'Photo Highlight');
        _galleryPickedIsVideo.add(isVideo);
        _statusMsg = 'Media added to draft gallery collage (${_galleryPickedUrls.length}/4)';
      });
    } catch (e) {
      setState(() => _statusMsg = 'Error uploading gallery item: $e');
    } finally {
      setState(() => _uploading = false);
    }
  }

  Future<void> _saveGallerySlide() async {
    if (_galleryPickedUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least 1 photo or video to the gallery.')),
      );
      return;
    }

    setState(() => _savingSlide = true);
    try {
      await FirebaseFirestore.instance.collection('slideshow').add({
        'type': 'gallery',
        'title': _galleryTitleCtrl.text.trim().isEmpty ? 'Team Highlights & Memories' : _galleryTitleCtrl.text.trim(),
        'galleryUrls': _galleryPickedUrls,
        'galleryCaptions': _galleryPickedCaptions,
        'galleryIsVideo': _galleryPickedIsVideo,
        'order': DateTime.now().millisecondsSinceEpoch,
        'enabled': true,
        'static': false,
      });

      setState(() {
        _galleryPickedUrls.clear();
        _galleryPickedCaptions.clear();
        _galleryPickedIsVideo.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gallery Showcase added to slideshow!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding gallery slide: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingSlide = false);
    }
  }

  // ── SLIDESHOW ROTATION MANAGEMENT METHODS ──────────────────────────────────

  Future<void> _deleteSlide(String docId, String? imageUrl) async {
    try {
      await FirebaseFirestore.instance.collection('slideshow').doc(docId).delete();
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          await FirebaseStorage.instance.refFromURL(imageUrl).delete();
        } catch (_) {}
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Slide removed from rotation!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error removing slide: $e')),
        );
      }
    }
  }

  Future<void> _toggleSlideEnabled(String docId, bool enabled) async {
    await FirebaseFirestore.instance.collection('slideshow').doc(docId).update({'enabled': enabled});
  }

  Future<void> _toggleSlideStatic(String docId, bool isStatic) async {
    final batch = FirebaseFirestore.instance.batch();
    if (isStatic) {
      final all = await FirebaseFirestore.instance.collection('slideshow').get();
      for (final d in all.docs) {
        if (d.id != docId && (d.data()['static'] == true)) {
          batch.update(d.reference, {'static': false});
        }
      }
    }
    batch.update(FirebaseFirestore.instance.collection('slideshow').doc(docId), {'static': isStatic});
    await batch.commit();
  }

  Future<void> _setSlideshowTheme(String theme) async {
    await FirebaseFirestore.instance.collection('meta').doc('settings').set({'slideshowTheme': theme}, SetOptions(merge: true));
  }

  Future<void> _setSlideshowDurationSeconds(int seconds) async {
    await FirebaseFirestore.instance.collection('meta').doc('settings').set({'slideshowDurationSeconds': seconds}, SetOptions(merge: true));
  }

  Future<void> _uploadEmployeeImage(String id, String name) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;

    setState(() {
      _uploading = true;
      _statusMsg = 'Uploading photo for $name...';
    });

    try {
      final fileName =
          'nominees/${id}_${DateTime.now().millisecondsSinceEpoch}';
      final ref = FirebaseStorage.instance.ref().child(fileName);

      if (kIsWeb) {
        await ref.putData(await file.readAsBytes());
      } else {
        await ref.putFile(File(file.path));
      }

      final url = await ref.getDownloadURL();
      await FirebaseFirestore.instance.collection('employees').doc(id).update({
        'photoUrl': url,
      });

      setState(() => _statusMsg = 'Updated photo for $name!');
    } catch (e) {
      setState(() => _statusMsg = 'Error updating photo: $e');
    } finally {
      setState(() => _uploading = false);
    }
  }

  Future<void> _announceWinner(String periodId, String winnerId) async {
    await FirebaseFirestore.instance
        .collection('votingPeriods')
        .doc(periodId)
        .set({
      'status': VotingStatus.reveal.name,
      'winnerId': winnerId,
      'celebrationMessage': 'Congratulations on winning Staff of the Month!',
    }, SetOptions(merge: true));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Winner revealed on the TV dashboard!')),
      );
    }
  }

  Future<void> _deleteEmployeeProfile(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Profile: $name?'),
        content: Text(
            'Are you sure you want to delete $name from the directory? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _statusMsg = 'Deleting profile for $name...');
    try {
      final empSnap = await FirebaseFirestore.instance.collection('employees').doc(id).get();
      final empData = empSnap.data();
      final empEmail = empData?['email']?.toString().toLowerCase().trim();

      await FirebaseFirestore.instance.collection('employees').doc(id).delete();

      try {
        await FirebaseFirestore.instance.collection('employeeAllowlist').doc(id).delete();
      } catch (_) {}

      if (empEmail != null && empEmail.isNotEmpty) {
        try {
          await FirebaseFirestore.instance.collection('employeeAllowlist').doc(empEmail).delete();
        } catch (_) {}
      }

      try {
        final allowlistSnap = await FirebaseFirestore.instance
            .collection('employeeAllowlist')
            .where('employeeId', isEqualTo: id)
            .get();
        for (final doc in allowlistSnap.docs) {
          await doc.reference.delete();
        }
      } catch (_) {}

      if (empEmail != null && empEmail.isNotEmpty) {
        try {
          final allowlistSnapEmail = await FirebaseFirestore.instance
              .collection('employeeAllowlist')
              .where('email', isEqualTo: empEmail)
              .get();
          for (final doc in allowlistSnapEmail.docs) {
            await doc.reference.delete();
          }
        } catch (_) {}
      }

      try {
        final metaSnap = await FirebaseFirestore.instance.collection('meta').doc('currentPeriod').get();
        final currentPid = metaSnap.data()?['periodId']?.toString();
        if (currentPid != null && currentPid.isNotEmpty) {
          await FirebaseFirestore.instance.collection('votingPeriods').doc(currentPid).set({
            'nomineeIds': FieldValue.arrayRemove([id]),
          }, SetOptions(merge: true));
        }
      } catch (_) {}

      setState(() => _statusMsg = 'Deleted profile for $name!');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profile for $name deleted from directory & active ballot.')),
        );
      }
    } catch (e) {
      setState(() => _statusMsg = 'Error deleting profile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting profile: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final period = ref.watch(currentPeriodProvider);
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Admin Banner Title
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.admin_panel_settings_rounded,
                    color: AppColors.gold, size: 20),
              ),
              const SizedBox(width: 10),
              const Text(
                'ADMIN CONTROL CENTER',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        ),

        // ── MODULE 1: FULL-SCREEN SLIDESHOW & WIDGETS SYSTEM ─────────────────
        _CupertinoSection(
          title: 'TV Slideshow & Full-Screen Widgets',
          icon: Icons.tv_rounded,
          iconColor: const Color(0xFF34C759), // Apple Green
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Theme selector for TV
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('meta')
                    .doc('settings')
                    .snapshots(),
                builder: (context, snapshot) {
                  final data = snapshot.data?.data() ?? {};
                  final tvLight = data['slideshowTheme'] == 'light';
                  final durationSeconds = (data['slideshowDurationSeconds'] as num?)?.toInt() ?? 10;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('TV Display Background Theme',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                              value: 'dark',
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_outlined, size: 16)),
                          ButtonSegment(
                              value: 'light',
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode_outlined, size: 16)),
                        ],
                        selected: {tvLight ? 'light' : 'dark'},
                        onSelectionChanged: (set) =>
                            _setSlideshowTheme(set.first),
                      ),
                      const SizedBox(height: 20),
                      const Text('Slideshow Rotation Interval',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 8),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 5, label: Text('5s')),
                          ButtonSegment(value: 10, label: Text('10s')),
                          ButtonSegment(value: 20, label: Text('20s')),
                          ButtonSegment(value: 60, label: Text('1m')),
                        ],
                        selected: {durationSeconds},
                        onSelectionChanged: (set) =>
                            _setSlideshowDurationSeconds(set.first),
                      ),
                    ],
                  );
                },
              ),
              const Divider(height: 32),

              // CREATE NEW SLIDES SECTION (TABS / EXPANSION CARDS)
              const Text(
                'ADD NEW FULL-SCREEN SLIDE TO ROTATION:',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Colors.grey),
              ),
              const SizedBox(height: 14),

              // 1. ADD PHOTO / VIDEO SLIDE BUTTON
              SizedBox(
                width: double.infinity,
                child: CupertinoButton(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  color: const Color(0xFF34C759),
                  borderRadius: BorderRadius.circular(16),
                  onPressed: _uploading ? null : _uploadSlideImage,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.video_library_rounded,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _uploading ? 'Processing & Uploading Media...' : '+ Add Photo / Video Slide (Max 10s Clip)',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. ADD FULL-SCREEN ANNOUNCEMENT CARD
              ExpansionTile(
                title: const Row(
                  children: [
                    Icon(Icons.campaign_rounded,
                        color: Color(0xFFFF9500), size: 22),
                    SizedBox(width: 10),
                    Text('+ Add Full-Screen Announcement Slide',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                collapsedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                backgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                collapsedBackgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                childrenPadding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _announcementTitleCtrl,
                    decoration: InputDecoration(
                      labelText: 'Header Title (e.g. IMPORTANT NOTICE)',
                      filled: true,
                      fillColor: isLight
                          ? Colors.white
                          : Colors.black.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _announcementTextCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Announcement Message Body...',
                      filled: true,
                      fillColor: isLight
                          ? Colors.white
                          : Colors.black.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _announcementTheme,
                    decoration: InputDecoration(
                      labelText: 'Color & Theme Preset',
                      filled: true,
                      fillColor: isLight
                          ? Colors.white
                          : Colors.black.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'neon_orange',
                          child: Text('Neon Orange (Apple StandBy)')),
                      DropdownMenuItem(
                          value: 'neon_blue',
                          child: Text('Neon Blue (Cupertino Tech)')),
                      DropdownMenuItem(
                          value: 'neon_purple',
                          child: Text('Vibrant Purple (Celebration)')),
                      DropdownMenuItem(
                          value: 'gold_luxury',
                          child: Text('Gold Luxury (Executive)')),
                      DropdownMenuItem(
                          value: 'dark_glass',
                          child: Text('Dark Glass & Green (Sleek)')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _announcementTheme = val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      color: const Color(0xFFFF9500),
                      borderRadius: BorderRadius.circular(14),
                      onPressed:
                          _savingSlide ? null : _addAnnouncementSlide,
                      child: const Text('Add Announcement to Slideshow',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 3. ADD CELEBRATION SLIDE (BIRTHDAY / STAFF OF THE MONTH)
              ExpansionTile(
                title: const Row(
                  children: [
                    Icon(Icons.cake_rounded,
                        color: Color(0xFFFFD60A), size: 22),
                    SizedBox(width: 10),
                    Text('+ Add Celebration Slide (Birthday / Staff of Month)',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                collapsedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                backgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                collapsedBackgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                childrenPadding: const EdgeInsets.all(16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: DropdownButtonFormField<String>(
                      initialValue: _celebrationType,
                      decoration: InputDecoration(
                        labelText: '🌟 Celebration Type',
                        filled: true,
                        fillColor: isLight
                            ? Colors.white
                            : Colors.black.withValues(alpha: 0.3),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'birthday',
                          child: Text('🎂 Birthday Celebration'),
                        ),
                        DropdownMenuItem(
                          value: 'staff_of_month',
                          child: Text('🏆 Staff of the Month'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _celebrationType = val;
                            if (val == 'staff_of_month' &&
                                (_bdayMsgCtrl.text.isEmpty ||
                                    _bdayMsgCtrl.text.contains('Wishing you a fantastic birthday'))) {
                              _bdayMsgCtrl.text =
                                  'Congratulations on being named Staff of the Month! Thank you for your incredible dedication and hard work!';
                            } else if (val == 'birthday' &&
                                (_bdayMsgCtrl.text.isEmpty ||
                                    _bdayMsgCtrl.text.contains('Congratulations on being named Staff of the Month'))) {
                              _bdayMsgCtrl.text =
                                  'Wishing you a fantastic birthday and another wonderful year!';
                            }
                          });
                        }
                      },
                    ),
                  ),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('employees')
                        .orderBy('name')
                        .snapshots(),
                    builder: (context, snap) {
                      final docs = snap.data?.docs ?? [];
                      if (docs.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: DropdownButtonFormField<String>(
                          initialValue: null,
                          decoration: InputDecoration(
                            labelText: '⚡ Quick Fill from Employee Directory',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                          items: docs.map((d) {
                            final data = d.data();
                            final name = data['name'] ?? 'Unknown';
                            final dept = data['department'] ?? '';
                            final label = dept.isNotEmpty ? '$name ($dept)' : name;
                            return DropdownMenuItem(
                              value: d.id,
                              child: Text(label),
                            );
                          }).toList(),
                          onChanged: (docId) {
                            if (docId == null) return;
                            final match = docs.firstWhere((d) => d.id == docId);
                            final data = match.data();
                            _bdayNameCtrl.text = data['name'] ?? '';
                            _bdayDeptCtrl.text = data['department'] ?? '';
                          },
                        ),
                      );
                    },
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _bdayNameCtrl,
                          decoration: InputDecoration(
                            labelText: 'Employee Name (e.g. Sarah Jenkins)',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _bdayDeptCtrl,
                          decoration: InputDecoration(
                            labelText: 'Department / Role (e.g. Marketing)',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_celebrationType == 'staff_of_month') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _awardMonthYearCtrl,
                      decoration: InputDecoration(
                        labelText: 'Award Month & Year (e.g. July 2026)',
                        filled: true,
                        fillColor: isLight
                            ? Colors.white
                            : Colors.black.withValues(alpha: 0.3),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bdayMsgCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: _celebrationType == 'staff_of_month'
                          ? 'Celebration / Congratulatory Message...'
                          : 'Birthday Wish Message...',
                      filled: true,
                      fillColor: isLight
                          ? Colors.white
                          : Colors.black.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // PRESET LAYOUT DROPDOWN
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _bdayLayout,
                          decoration: InputDecoration(
                            labelText: 'Preset Layout',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'dual_pane',
                                child: Text('Dual Pane (Side by Side)')),
                            DropdownMenuItem(
                                value: 'top_down',
                                child: Text('Top Down (Circular Banner)')),
                            DropdownMenuItem(
                                value: 'split_card',
                                child: Text('Split Card (Apple StandBy)')),
                            DropdownMenuItem(
                                value: 'hero_center',
                                child: Text('Hero Center (Luxury Gold)')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _bdayLayout = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      // EFFECT DROPDOWN
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _bdayEffect,
                          decoration: InputDecoration(
                            labelText: 'Celebration Effect',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'confetti',
                                child: Text('🎉 Confetti Shower')),
                            DropdownMenuItem(
                                value: 'balloons',
                                child: Text('🎈 Floating Balloons')),
                            DropdownMenuItem(
                                value: 'sparkles',
                                child: Text('✨ Golden Sparkles')),
                            DropdownMenuItem(
                                value: 'none', child: Text('None (Static)')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _bdayEffect = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      color: const Color(0xFFFFD60A),
                      borderRadius: BorderRadius.circular(14),
                      onPressed: _savingSlide ? null : _addBirthdaySlide,
                      child: const Text('Add Birthday Slide to Rotation',
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 4. ADD UPCOMING EVENT CARD
              ExpansionTile(
                title: const Row(
                  children: [
                    Icon(Icons.event_available_rounded,
                        color: Color(0xFF5856D6), size: 22),
                    SizedBox(width: 10),
                    Text('+ Add Upcoming Event Slide',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                collapsedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                backgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                collapsedBackgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                childrenPadding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _eventTitleCtrl,
                    decoration: InputDecoration(
                      labelText: 'Event Title (e.g. Quarterly Town Hall)',
                      filled: true,
                      fillColor: isLight
                          ? Colors.white
                          : Colors.black.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _eventDateCtrl,
                          decoration: InputDecoration(
                            labelText: 'Date (e.g. Friday, Aug 15)',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _eventTimeCtrl,
                          decoration: InputDecoration(
                            labelText: 'Time (e.g. 2:00 PM - 3:30 PM)',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _eventLocationCtrl,
                          decoration: InputDecoration(
                            labelText: 'Location (e.g. Main Hall A)',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _eventCategory,
                          decoration: InputDecoration(
                            labelText: 'Category Badge',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'presentation', child: Text('📊 Presentation')),
                            DropdownMenuItem(value: 'training', child: Text('🎓 Training')),
                            DropdownMenuItem(value: 'meeting', child: Text('🤝 Meeting')),
                            DropdownMenuItem(value: 'party', child: Text('🎉 Celebration')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _eventCategory = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      color: const Color(0xFF5856D6),
                      borderRadius: BorderRadius.circular(14),
                      onPressed: _savingSlide ? null : _addUpcomingSlide,
                      child: const Text('Add Upcoming Event Slide to Rotation',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 5. ADD CLOCK & WEATHER CARD
              ExpansionTile(
                title: const Row(
                  children: [
                    Icon(Icons.access_time_filled_rounded,
                        color: Color(0xFF007AFF), size: 22),
                    SizedBox(width: 10),
                    Text('+ Add Clock & Weather Panel Slide',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                collapsedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                backgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                collapsedBackgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                childrenPadding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _weatherCityCtrl,
                          decoration: InputDecoration(
                            labelText: 'City / Office Label (e.g. OFFICE HQ)',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _weatherTempCtrl,
                          decoration: InputDecoration(
                            labelText: 'Temperature (e.g. 24°C)',
                            filled: true,
                            fillColor: isLight
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _weatherCondition,
                    decoration: InputDecoration(
                      labelText: 'Weather Condition Icon',
                      filled: true,
                      fillColor: isLight
                          ? Colors.white
                          : Colors.black.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Sunny', child: Text('☀️ Sunny / Clear')),
                      DropdownMenuItem(value: 'Cloudy', child: Text('☁️ Cloudy / Overcast')),
                      DropdownMenuItem(value: 'Rainy', child: Text('🌧️ Rainy / Stormy')),
                      DropdownMenuItem(value: 'Snowy', child: Text('❄️ Snowy / Winter')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _weatherCondition = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      color: const Color(0xFF007AFF),
                      borderRadius: BorderRadius.circular(14),
                      onPressed: _savingSlide ? null : _addClockWeatherSlide,
                      child: const Text('Add Clock & Weather Slide to Rotation',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 6. ADD GALLERY SHOWCASE CARD
              ExpansionTile(
                title: const Row(
                  children: [
                    Icon(Icons.photo_library_rounded,
                        color: Color(0xFFBF5AF2), size: 22),
                    SizedBox(width: 10),
                    Text('+ Add Gallery Showcase Collage Slide',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                collapsedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                backgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                collapsedBackgroundColor: isLight
                    ? Colors.grey.shade100
                    : Colors.white.withValues(alpha: 0.04),
                childrenPadding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _galleryTitleCtrl,
                    decoration: InputDecoration(
                      labelText: 'Collage Title (e.g. Team Highlights)',
                      filled: true,
                      fillColor: isLight
                          ? Colors.white
                          : Colors.black.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_galleryPickedUrls.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _galleryPickedUrls.asMap().entries.map((e) {
                        final i = e.key;
                        final isVid = _galleryPickedIsVideo[i];
                        return Chip(
                          avatar: Icon(isVid ? Icons.videocam : Icons.photo, size: 16),
                          label: Text('Item #${i + 1}'),
                          onDeleted: () {
                            setState(() {
                              _galleryPickedUrls.removeAt(i);
                              _galleryPickedCaptions.removeAt(i);
                              _galleryPickedIsVideo.removeAt(i);
                            });
                          },
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _uploading || _galleryPickedUrls.length >= 4
                              ? null
                              : _pickAndAddGalleryMedia,
                          icon: const Icon(Icons.add_a_photo_rounded),
                          label: Text(_galleryPickedUrls.length >= 4
                              ? 'Max 4 Items Reached'
                              : 'Add Photo/Video (${_galleryPickedUrls.length}/4)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      color: const Color(0xFFBF5AF2),
                      borderRadius: BorderRadius.circular(14),
                      onPressed: _savingSlide || _galleryPickedUrls.isEmpty
                          ? null
                          : _saveGallerySlide,
                      child: const Text('Save Gallery Showcase to Rotation',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const Divider(height: 36),

              // LIST OF ALL SLIDES IN ROTATION (IMAGES, ANNOUNCEMENTS, BIRTHDAYS)
              const Text(
                'CURRENT SLIDESHOW ROTATION LIST (ALL ITEMS SHARE ATTRIBUTES):',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Colors.grey),
              ),
              if (_statusMsg != null) ...[
                const SizedBox(height: 8),
                Text(_statusMsg!,
                    style: const TextStyle(
                        color: AppColors.periwinkle, fontSize: 13)),
              ],
              const SizedBox(height: 14),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('slideshow')
                    .orderBy('order')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CupertinoActivityIndicator());
                  }
                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('No slides currently in rotation.',
                          style: TextStyle(color: AppColors.textSecondary)),
                    );
                  }
                  return Column(
                    children: docs.map((doc) {
                      final data = doc.data();
                      final id = doc.id;
                      final type = data['type'] ?? 'image';
                      final url = data['imageUrl'] as String?;
                      final caption = data['caption'] ?? 'Slide';
                      final enabled = data['enabled'] != false;
                      final isStatic = data['static'] == true;

                      // Display info based on slide type
                      String titleText;
                      String subText;
                      IconData typeIcon;
                      Color typeColor;

                      if (type == 'announcement') {
                        titleText = '[Announcement] ${data['title'] ?? 'Notice'}';
                        subText = '${data['text'] ?? ''}';
                        typeIcon = Icons.campaign_rounded;
                        typeColor = const Color(0xFFFF9500);
                      } else if (type == 'birthday') {
                        titleText = '[Birthday] ${data['employeeName'] ?? 'Teammate'}';
                        subText =
                            'Layout: ${data['layoutPreset'] ?? 'dual_pane'} • Effect: ${data['effect'] ?? 'confetti'}';
                        typeIcon = Icons.cake_rounded;
                        typeColor = const Color(0xFFFFD60A);
                      } else if (type == 'upcoming') {
                        titleText = '[Upcoming Event] ${data['title'] ?? 'Event'}';
                        subText = '${data['eventCategory']?.toString().toUpperCase() ?? ''} • ${data['eventDate'] ?? ''} at ${data['eventTime'] ?? ''}';
                        typeIcon = Icons.event_available_rounded;
                        typeColor = const Color(0xFF5856D6);
                      } else if (type == 'clock_weather') {
                        titleText = '[Clock & Weather] ${data['weatherCity'] ?? 'OFFICE'} • ${data['weatherTemp'] ?? ''}';
                        subText = 'Condition: ${data['weatherCondition'] ?? 'Sunny'}';
                        typeIcon = Icons.access_time_filled_rounded;
                        typeColor = const Color(0xFF007AFF);
                      } else if (type == 'gallery') {
                        titleText = '[Gallery Showcase] ${data['title'] ?? 'Highlights'}';
                        final count = (data['galleryUrls'] as List?)?.length ?? 0;
                        subText = '$count Media Items in Collage Grid';
                        typeIcon = Icons.photo_library_rounded;
                        typeColor = const Color(0xFFBF5AF2);
                      } else if (data['isVideo'] == true) {
                        titleText = '[Video Slide] $caption';
                        subText = 'Looping Video Clip (Max 10s)';
                        typeIcon = Icons.video_library_rounded;
                        typeColor = const Color(0xFFFF2D55);
                      } else {
                        titleText = '[Photo Slide] $caption';
                        subText = 'Standard Image Slide';
                        typeIcon = Icons.image_rounded;
                        typeColor = const Color(0xFF34C759);
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isLight
                              ? Colors.grey.shade100
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: isStatic
                              ? Border.all(color: AppColors.gold, width: 2)
                              : Border.all(
                                  color: Colors.white.withValues(alpha: 0.06)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: typeColor.withValues(alpha: 0.15),
                                border: Border.all(
                                    color: typeColor.withValues(alpha: 0.4)),
                                image: (type == 'image' &&
                                        url != null &&
                                        url.isNotEmpty)
                                    ? DecorationImage(
                                        image: NetworkImage(url),
                                        fit: BoxFit.cover)
                                    : null,
                              ),
                              child: (type != 'image' || url == null || url.isEmpty)
                                  ? Icon(typeIcon, color: typeColor, size: 30)
                                  : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    titleText,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    subText,
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: isLight
                                            ? Colors.black54
                                            : Colors.white60),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 16,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text('Rotate:',
                                              style: TextStyle(fontSize: 13)),
                                          const SizedBox(width: 6),
                                          CupertinoSwitch(
                                            value: enabled,
                                            activeTrackColor:
                                                const Color(0xFF34C759),
                                            onChanged: (v) =>
                                                _toggleSlideEnabled(id, v),
                                          ),
                                        ],
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            _toggleSlideStatic(id, !isStatic),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: isStatic
                                                ? AppColors.gold
                                                    .withValues(alpha: 0.25)
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                                color: isStatic
                                                    ? AppColors.gold
                                                    : Colors.grey.shade600),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                  isStatic
                                                      ? Icons.push_pin_rounded
                                                      : Icons
                                                          .push_pin_outlined,
                                                  size: 14,
                                                  color: isStatic
                                                      ? AppColors.gold
                                                      : Colors.grey),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Pin Static',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: isStatic
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                  color: isStatic
                                                      ? AppColors.gold
                                                      : Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: Color(0xFFFF3B30)),
                              tooltip: 'Remove from slideshow',
                              onPressed: () => _deleteSlide(id, url),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // ── MODULE 2: VOTING PERIOD STATUS ───────────────────────────────────
        _CupertinoSection(
          title: 'Voting Period & Status',
          icon: Icons.how_to_vote_rounded,
          iconColor: const Color(0xFF007AFF), // Apple Blue
          child: period.when(
            loading: () => const Center(child: CupertinoActivityIndicator()),
            error: (_, __) => const Text('Error loading period'),
            data: (p) {
              if (p == null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('No active voting period set.',
                        style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 14),
                    const Text('Start a New Voting Period',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _periodIdCtrl,
                            decoration: InputDecoration(
                              hintText: 'Period ID (e.g. 2026-07)',
                              filled: true,
                              fillColor: isLight
                                  ? Colors.grey.shade100
                                  : Colors.white.withValues(alpha: 0.05),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          color: const Color(0xFF007AFF),
                          borderRadius: BorderRadius.circular(14),
                          onPressed: _startNewPeriod,
                          child: const Text('Start Now',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ],
                );
              }

              // Active Period Card
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Period: ${p.id}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      _StatusBadge(status: p.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Change Mode on TV Dashboard:',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: VotingStatus.values.map((s) {
                      final isCurrent = p.status == s;
                      return GestureDetector(
                        onTap: () => _changeStatus(p.id, s),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? const Color(0xFF007AFF)
                                : (isLight
                                    ? Colors.grey.shade200
                                    : Colors.white.withValues(alpha: 0.08)),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isCurrent
                                  ? const Color(0xFF007AFF)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            s.name.toUpperCase(),
                            style: TextStyle(
                              color: isCurrent
                                  ? Colors.white
                                  : (isLight ? Colors.black87 : Colors.white),
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Nominee Roster Sync:',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => _syncAllStaffToActiveBallot(p.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF34C759).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF34C759)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.sync_rounded, color: Color(0xFF34C759), size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Sync All Directory Staff to Active Ballot',
                            style: TextStyle(
                              color: Color(0xFF34C759),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        // ── MODULE 3A: DEPARTMENT & EMPLOYEE DIRECTORY ───────────────────────
        _CupertinoSection(
          title: 'Department & Employee Directory',
          icon: Icons.badge_rounded,
          iconColor: const Color(0xFF5856D6), // Apple Purple
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'MANAGE DEPARTMENTS',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Colors.grey),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _deptNameCtrl,
                      decoration: InputDecoration(
                        hintText: 'New Department (e.g. Marketing)',
                        isDense: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addDepartment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5856D6),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Add Dept'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('departments')
                    .orderBy('name')
                    .snapshots(),
                builder: (context, snap) {
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Text('No departments created yet.',
                        style: TextStyle(fontSize: 13, color: Colors.grey));
                  }
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: docs.map((d) {
                      final name = d.id;
                      return Chip(
                        label: Text(name,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        deleteIcon: const Icon(Icons.close_rounded, size: 16),
                        onDeleted: () => _removeDepartment(name),
                      );
                    }).toList(),
                  );
                },
              ),
              const Divider(height: 32),
              const Text(
                'ADD EMPLOYEE TO DIRECTORY',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Colors.grey),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _dirEmpNameCtrl,
                decoration: InputDecoration(
                  hintText: 'Employee Full Name',
                  isDense: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _dirEmpEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Company Email (Optional - adds to allowlist)',
                  isDense: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('departments')
                    .orderBy('name')
                    .snapshots(),
                builder: (context, snap) {
                  final docs = snap.data?.docs ?? [];
                  final depts = docs.map((d) => d.id).toList();
                  if (_dirSelectedDept != null && !depts.contains(_dirSelectedDept)) {
                    _dirSelectedDept = null;
                  }
                  return DropdownButtonFormField<String>(
                    initialValue: _dirSelectedDept,
                    decoration: InputDecoration(
                      hintText: 'Select Department',
                      isDense: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    items: depts
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (val) {
                      setState(() => _dirSelectedDept = val);
                    },
                  );
                },
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _savingSlide ? null : _addDirectoryEmployee,
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Add Employee to Directory'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5856D6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // ── MODULE 3: STAFF PROFILES & WINNER REVEAL ─────────────────────────
        _CupertinoSection(
          title: 'Staff Profiles & Winner Reveal',
          icon: Icons.emoji_events_rounded,
          iconColor: const Color(0xFFFFCC00), // Apple Gold
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream:
                FirebaseFirestore.instance.collection('employees').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CupertinoActivityIndicator());
              }
              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return const Text(
                    'No staff profiles created yet. Staff need to sign in once to create their profile.');
              }
              final p = period.valueOrNull;

              return Column(
                children: docs.map((doc) {
                  final data = doc.data();
                  final id = doc.id;
                  final name = data['name'] ?? 'Unknown';
                  final department = data['department'] ?? '';
                  final photoUrl = data['photoUrl'] as String?;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isLight
                          ? Colors.grey.shade100
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.gold,
                          backgroundImage:
                              photoUrl != null ? NetworkImage(photoUrl) : null,
                          child: photoUrl == null
                              ? Text(
                                  name.isNotEmpty
                                      ? name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black),
                                )
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                              Text(department,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.photo_camera_rounded,
                              color: AppColors.periwinkle),
                          tooltip: 'Upload photo',
                          onPressed: _uploading
                              ? null
                              : () => _uploadEmployeeImage(id, name),
                        ),
                        if (p != null) ...[
                          const SizedBox(width: 6),
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            color: AppColors.gold,
                            borderRadius: BorderRadius.circular(14),
                            onPressed: () => _announceWinner(p.id, id),
                            child: const Text(
                              'Make Winner',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13),
                            ),
                          ),
                        ],
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: Colors.redAccent),
                          tooltip: 'Delete profile',
                          onPressed: () => _deleteEmployeeProfile(id, name),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Cupertino-inset grouped style container for Apple StandBy design.
class _CupertinoSection extends StatelessWidget {
  const _CupertinoSection({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header with Apple-style colored icon badge
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Status Badge displaying active, reveal, or closed state
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final VotingStatus status;

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case VotingStatus.active:
        color = const Color(0xFF34C759); // Apple Green
        break;
      case VotingStatus.reveal:
        color = const Color(0xFFFF9500); // Apple Orange
        break;
      case VotingStatus.closed:
      case VotingStatus.upcoming:
        color = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.name.toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
