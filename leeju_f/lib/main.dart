import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const LeejuFamilyApp());
}

class LeejuFamilyApp extends StatelessWidget {
  const LeejuFamilyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const pink = Color(0xFFE879B9);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'leeju_f',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: pink),
        scaffoldBackgroundColor: const Color(0xFFFFF6FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFE4F2),
          foregroundColor: Color(0xFF7B2857),
          centerTitle: true,
        ),
      ),
      home: const PhoneLoginPage(),
    );
  }
}

class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});
  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final phone = TextEditingController();
  final code = TextEditingController();
  String? verificationId;
  bool sending = false;
  String message = '';

  Future<void> sendCode() async {
    setState(() { sending = true; message = ''; });
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phone.text.trim(),
      verificationCompleted: (credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
        if (mounted) openAlbum();
      },
      verificationFailed: (e) {
        if (mounted) setState(() => message = e.message ?? '인증에 실패했습니다.');
      },
      codeSent: (id, _) {
        if (mounted) setState(() { verificationId = id; message = '인증번호를 문자로 보냈습니다.'; });
      },
      codeAutoRetrievalTimeout: (id) => verificationId = id,
    );
    if (mounted) setState(() => sending = false);
  }

  Future<void> confirmCode() async {
    final id = verificationId;
    if (id == null) return;
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: id, smsCode: code.text.trim());
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (mounted) openAlbum();
    } on FirebaseAuthException catch (e) {
      setState(() => message = e.message ?? '인증번호를 확인해 주세요.');
    }
  }

  void openAlbum() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const FamilyAlbumPage()));
  }

  @override
  void dispose() { phone.dispose(); code.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('leeju_f · 가족 앨범')),
    body: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.photo_album_rounded, size: 76, color: Color(0xFFE879B9)),
          const SizedBox(height: 12),
          const Text('우리 가족의 소중한 추억', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF7B2857))),
          const SizedBox(height: 24),
          TextField(controller: phone, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: '휴대폰 번호 (+82...)', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          FilledButton(onPressed: sending ? null : sendCode,
            child: Text(sending ? '전송 중...' : '인증번호 받기')),
          if (verificationId != null) ...[
            const SizedBox(height: 12),
            TextField(controller: code, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '문자 인증번호', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            FilledButton(onPressed: confirmCode, child: const Text('인증하고 시작하기')),
          ],
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF9D4777))),
          const SizedBox(height: 18),
          const Text('Firebase Console에서 전화번호 로그인을 활성화한 뒤 사용할 수 있습니다.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
      ),
    )),
  );
}

class FamilyAlbumPage extends StatefulWidget {
  const FamilyAlbumPage({super.key});
  @override
  State<FamilyAlbumPage> createState() => _FamilyAlbumPageState();
}

class _FamilyAlbumPageState extends State<FamilyAlbumPage> {
  static const members = ['아빠', '엄마', '자녀 1', '자녀 2'];
  String selected = '전체';
  final picker = ImagePicker();

  Future<void> addPhoto() async {
    final member = selected == '전체' ? '엄마' : selected;
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (image == null) return;
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final ref = FirebaseStorage.instance.ref('family/$uid/$stamp-${image.name}');
    await ref.putData(await image.readAsBytes());
    final url = await ref.getDownloadURL();
    await FirebaseFirestore.instance.collection('family_photos').add({
      'ownerUid': uid,
      'member': member,
      'imageUrl': url,
      'createdAt': FieldValue.serverTimestamp(),
      'takenAt': DateTime.now().toIso8601String(),
      'fileName': image.name,
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('우리 가족 앨범'), actions: [
      IconButton(tooltip: '로그아웃', onPressed: () async {
        await FirebaseAuth.instance.signOut();
        if (mounted) Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const PhoneLoginPage()));
      }, icon: const Icon(Icons.logout)),
    ]),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: addPhoto, icon: const Icon(Icons.add_a_photo), label: const Text('사진 추가')),
    body: Column(children: [
      const SizedBox(height: 14),
      Wrap(spacing: 8, children: ['전체', ...members].map((m) =>
        ChoiceChip(label: Text(m), selected: selected == m,
          onSelected: (_) => setState(() => selected = m))).toList()),
      const SizedBox(height: 12),
      Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('family_photos')
          .where('ownerUid', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
          .orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('사진을 불러오지 못했습니다. Firestore 설정을 확인해 주세요.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs.where((d) =>
            selected == '전체' || d.data()['member'] == selected).toList();
          if (docs.isEmpty) return const Center(child: Text('아직 사진이 없어요. 첫 추억을 추가해 보세요 ♡'));
          return GridView.builder(padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemCount: docs.length, itemBuilder: (context, i) {
              final data = docs[i].data();
              final date = data['takenAt'] as String? ?? '';
              return ClipRRect(borderRadius: BorderRadius.circular(16),
                child: Stack(fit: StackFit.expand, children: [
                  Image.network(data['imageUrl'] as String, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFFF7D8EA),
                      child: Icon(Icons.broken_image)),
                  ),
                  Align(alignment: Alignment.bottomCenter, child: Container(
                    width: double.infinity, padding: const EdgeInsets.all(8),
                    color: Colors.black54, child: Text(
                      '${data['member']} · ${date.isEmpty ? '' : DateFormat('yyyy.MM.dd').format(DateTime.parse(date))}',
                      style: const TextStyle(color: Colors.white, fontSize: 12))),
                  ),
                ]),
              );
            }),
          );
        },
      )),
    ]),
  );
}
