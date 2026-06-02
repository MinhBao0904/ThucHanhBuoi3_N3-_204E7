import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/profile_model.dart';
import '../database/database_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileModel?   _profile;
  bool            _isLoading = true;
  final _db       = DatabaseHelper();
  final _expanded = <String>{};

  // ──────────── Lifecycle ────────────
  @override
  void initState() {
    super.initState();
    _loadOrCreate();
  }

  Future<void> _loadOrCreate() async {
    setState(() => _isLoading = true);
    final list = await _db.getAllProfiles();

    if (list.isEmpty) {
      final def = ProfileModel(
        name:      'Nguyễn Văn A',
        email:     '@2xxxxx@st.utc2.edu.vn',
        location:  'California, USA',
        followers: 120000,
        following: 23000,
        skills:    ['Leadership', 'Teamwork', 'Visioner', 'Target oriented', 'Consistent'],
      );
      final newId = await _db.insertProfile(def);
      setState(() {
        _profile   = def.copyWith(id: newId);
        _isLoading = false;
      });
    } else {
      setState(() {
        _profile   = list.first;
        _isLoading = false;
      });
    }
  }

  Future<void> _save(ProfileModel updated) async {
    await _db.updateProfile(updated);
    setState(() => _profile = updated);
  }

  void _toggle(String key) => setState(() {
    _expanded.contains(key) ? _expanded.remove(key) : _expanded.add(key);
  });

  // ──────────── Build ────────────────
 @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: kBackground,
      // BỎ SafeArea ở đây để header có thể tràn lên trên cùng
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              // BỎ padding mặc định ở đây để phần tử đầu tiên (header) chạm sát lề
              child: Column(
                children: [
                  _buildHeader(context), // Truyền context để lấy chiều cao status bar
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildSections(), // Chỉ thêm padding cho phần nội dung bên dưới
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SafeArea(child: _buildBottomNav()), // Thêm SafeArea cho phần Bottom Nav
        ],
      ),
    );
  }

  // ──────────── Header ───────────────
  Widget _buildHeader(BuildContext context) {
    // Lấy chiều cao của thanh trạng thái (Status bar)
    final paddingTop = MediaQuery.of(context).padding.top;

    return Container(
      decoration: const BoxDecoration(
        // Chỉ bo góc ở phía dưới, trên cùng sát viền
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        gradient: LinearGradient(
          colors: [Color(0xFF2C225B), Color(0xFF130160)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      // Cộng thêm paddingTop để text không bị đè lên thanh pin/sóng
      padding: EdgeInsets.fromLTRB(16, paddingTop + 16, 16, 16),
      child: Column(
        children: [
          // Row 1: Nút Share & Settings, hiển thị Location
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _profile!.location,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
              Row(
                children: [
                  _iconBtn(Icons.reply, () {}),
                  const SizedBox(width: 8),
                  _iconBtn(Icons.settings_outlined, () {}),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Avatar, Name & Email (Thiết kế chuẩn cho Profile)
          const CircleAvatar(
            radius: 35,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, size: 40, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            _profile!.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            _profile!.email,
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 20),

          // Row 3: Stats & Edit Profile
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  _statText('${_fmt(_profile!.followers)}', ' Follower'),
                  const SizedBox(width: 16),
                  _statText('${_fmt(_profile!.following)}', ' Following'),
                ],
              ),
              GestureDetector(
                onTap: _showEditProfile,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Edit profile',
                        style: TextStyle(fontSize: 12, color: Colors.white),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.edit_outlined, size: 14, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statText(String count, String label) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: count,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          TextSpan(
            text: label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // ──────────── Sections ─────────────
  static const _sections = [
    {'key': 'about',  'label': 'About me',        'icon': Icons.person_outline},
    {'key': 'work',   'label': 'Work experience', 'icon': Icons.work_outline},
    {'key': 'edu',    'label': 'Education',       'icon': Icons.school_outlined},
    {'key': 'skill',  'label': 'Skill',           'icon': Icons.workspaces_outline}, // Đã đổi icon cho giống ảnh
    {'key': 'lang',   'label': 'Language',        'icon': Icons.language},
    {'key': 'award',  'label': 'Appreciation',    'icon': Icons.emoji_events_outlined},
  ];

  Widget _buildSections() {
    return Column(
      children: _sections.map((sec) {
        final key = sec['key'] as String;
        return Container(
          margin: const EdgeInsets.only(bottom: 12), // Tách rời các thẻ
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: _sectionTile(
            key:   key,
            label: sec['label'] as String,
            icon:  sec['icon'] as IconData,
          ),
        );
      }).toList(),
    );
  }

  Widget _sectionTile({
    required String   key,
    required String   label,
    required IconData icon,
  }) {
    final open = _expanded.contains(key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Icon(icon, color: kPrimaryOrange, size: 24), // Xóa khung nền của icon
          title: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: kPrimaryDark,
            ),
          ),
          trailing: GestureDetector(
            onTap: () => _toggle(key),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: kPrimaryOrange.withOpacity(0.1), // Nền cam nhạt, hình tròn
                shape: BoxShape.circle,
              ),
              child: Icon(
                open ? Icons.remove : Icons.add,
                color: kPrimaryOrange,
                size: 16,
              ),
            ),
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _sectionContent(key),
          ),
      ],
    );
  }

  Widget _sectionContent(String key) {
    switch (key) {
      case 'about': return _aboutContent();
      case 'skill': return _skillContent();
      default:      return _genericContent(key);
    }
  }

  Widget _aboutContent() {
    final text = _profile!.aboutMe;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              text.isEmpty ? 'Chưa có thông tin...' : text,
              style: TextStyle(
                fontSize: 13,
                color: text.isEmpty ? Colors.grey : Colors.black87,
              ),
            ),
          ),
          GestureDetector(
            onTap: _showEditAbout,
            child: const Icon(Icons.edit_outlined, color: kPrimaryOrange, size: 17),
          ),
        ],
      ),
    );
  }

  Widget _skillContent() {
    final skills = _profile!.skills;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ...skills.take(5).map((s) => _chip(s)),
            if (skills.length > 5)
              _chip('+${skills.length - 5} more', isMore: true),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: _showEditSkill,
            child: const Icon(Icons.edit_outlined, color: kPrimaryOrange, size: 17),
          ),
        ),
      ],
    );
  }

  Widget _genericContent(String key) {
    return Center(
      child: TextButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.add, color: kPrimaryOrange),
        label: const Text(
          'Thêm thông tin',
          style: TextStyle(color: kPrimaryOrange),
        ),
      ),
    );
  }

  Widget _chip(String label, {bool isMore = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isMore ? kPrimaryOrange.withOpacity(0.1) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isMore ? kPrimaryOrange : Colors.grey.shade300,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: isMore ? kPrimaryOrange : Colors.black87,
        ),
      ),
    );
  }

  // ──────────── Bottom Navigation ──────────────
  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navIcon(Icons.home_outlined),
          _navIcon(Icons.workspaces_outline, isActive: true), // Icon thứ 2 được active theo ảnh
          // FAB central (Nút +)
          Container(
            width: 48, height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: kPrimaryDark, // Trùng màu xanh đậm
            ),
            child: const Icon(Icons.add, color: Colors.white),
          ),
          _navIcon(Icons.chat_bubble_outline),
          _navIcon(Icons.bookmark_outline),
        ],
      ),
    );
  }

  Widget _navIcon(IconData icon, {bool isActive = false}) => IconButton(
    icon: Icon(icon, color: isActive ? kPrimaryOrange : Colors.grey, size: 28),
    onPressed: () {},
  );

  Widget _iconBtn(IconData icon, VoidCallback onTap) => IconButton(
    icon: Icon(icon, color: Colors.white),
    onPressed: onTap,
    iconSize: 22,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(),
  );

  // ──────────── Dialogs ──────────────
  // (Các hàm showDialog được giữ nguyên logic vì không ảnh hưởng đến UI chính)
  void _showEditAbout() {
    final ctrl = TextEditingController(text: _profile!.aboutMe);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('About me'),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Tell me about you...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimaryDark),
            onPressed: () async {
              await _save(_profile!.copyWith(aboutMe: ctrl.text.trim()));
              Navigator.pop(context);
            },
            child: const Text('SAVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditSkill() {
    List<String> tmp = List.from(_profile!.skills);
    final ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Skill'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: tmp.asMap().entries.map((e) {
                    final isLast = e.key == tmp.length - 1;
                    return Chip(
                      label: Text(e.value, style: const TextStyle(fontSize: 12)),
                      backgroundColor: isLast ? kPrimaryOrange : Colors.grey.shade200,
                      deleteIconColor: isLast ? Colors.white : Colors.grey,
                      labelStyle: TextStyle(
                        color: isLast ? Colors.white : Colors.black87,
                      ),
                      onDeleted: () => setState(() => tmp.removeAt(e.key)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        decoration: InputDecoration(
                          hintText: 'Thêm kỹ năng...',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryOrange,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        final v = ctrl.text.trim();
                        if (v.isNotEmpty) {
                          setState(() { tmp.add(v); ctrl.clear(); });
                        }
                      },
                      child: const Text('+', style: TextStyle(color: Colors.white, fontSize: 18)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CLOSE', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kPrimaryDark),
              onPressed: () async {
                await _save(_profile!.copyWith(skills: tmp));
                Navigator.pop(context);
              },
              child: const Text('SAVE', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfile() {
    final namCtrl  = TextEditingController(text: _profile!.name);
    final emlCtrl  = TextEditingController(text: _profile!.email);
    final locCtrl  = TextEditingController(text: _profile!.location);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Cho phép đẩy lên khi bật bàn phím
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24, // Tránh bàn phím che
          left: 20, right: 20, top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Edit Profile',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kPrimaryDark),
            ),
            const SizedBox(height: 20),
            
            _field(namCtrl, 'Họ tên',    Icons.person_outline),
            const SizedBox(height: 16),
            _field(emlCtrl, 'Email',     Icons.email_outlined),
            const SizedBox(height: 16),
            _field(locCtrl, 'Địa điểm', Icons.location_on_outlined),
            
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  await _save(_profile!.copyWith(
                    name:     namCtrl.text.trim(),
                    email:    emlCtrl.text.trim(),
                    location: locCtrl.text.trim(),
                  ));
                  Navigator.pop(context);
                },
                child: const Text('SAVE CHANGES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon) => TextField(
    controller: c,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 18, color: kPrimaryOrange),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      isDense: true,
    ),
  );

  // ──────────── Helper ───────────────
  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000)    return '${(n / 1000).toStringAsFixed(0)}k';
    return n.toString();
  }
}