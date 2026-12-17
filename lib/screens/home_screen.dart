import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/family_album.dart';
import '../providers/album_provider.dart';
import '../services/notification_service.dart';
import 'album_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _pickAndAdd(
    BuildContext context,
    FamilyMember member,
    ImageSource source,
  ) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, imageQuality: 85);
    if (file == null || !context.mounted) return;

    await context.read<AlbumProvider>().addPhotoToMember(
          member.id,
          file.path,
          '${member.name}의 추억',
        );
    await NotificationService.showSavedNotification(member.name);
  }

  void _showAddMemberDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF281838),
        title: const Text('가족 구성원 추가'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: '이름 입력 (예: 첫째, 둘째)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () {
              context.read<AlbumProvider>().addMember(controller.text);
              Navigator.pop(ctx);
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final members = context.watch<AlbumProvider>().members;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'leeju_f',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: Color(0xFFFFB7D5),
          ),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1, color: Color(0xFFFFB7D5)),
            onPressed: () => _showAddMemberDialog(context),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.85,
        ),
        itemCount: members.length,
        itemBuilder: (context, index) {
          final member = members[index];
          final cover = member.photos.isNotEmpty ? member.photos.first.path : null;

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFF3A1E4D), Color(0xFF231333)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: const Color(0xFFFFB7D5).withOpacity(0.5),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF5FA2).withOpacity(0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AlbumDetailScreen(memberId: member.id),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
                      child: cover != null
                          ? Image.file(File(cover), width: double.infinity, fit: BoxFit.cover)
                          : const Center(
                              child: Icon(Icons.photo_album_rounded,
                                  size: 48, color: Color(0xFFFFB7D5)),
                            ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '사진 ${member.photos.length}장',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFFFFB7D5),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.camera_alt, size: 18),
                            onPressed: () => _pickAndAdd(context, member, ImageSource.camera),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.photo_library, size: 18),
                            onPressed: () => _pickAndAdd(context, member, ImageSource.gallery),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
