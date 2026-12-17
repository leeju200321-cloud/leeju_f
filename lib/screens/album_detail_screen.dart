import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/family_album.dart';
import '../providers/album_provider.dart';
import '../services/notification_service.dart';

class AlbumDetailScreen extends StatelessWidget {
  final String memberId;

  const AlbumDetailScreen({super.key, required this.memberId});

  Future<void> _pickPhoto(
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

  void _openPhotoViewer(
    BuildContext context,
    FamilyMember member,
    PhotoItem photo,
  ) {
    final memoController = TextEditingController(text: photo.memo);

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF281838),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: const Color(0xFFFFB7D5).withOpacity(0.5)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(photo.path),
                  height: 280,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '촬영일: ${photo.createdAt}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFFFB7D5),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: memoController,
                decoration: const InputDecoration(
                  labelText: '메모 수정',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      await context
                          .read<AlbumProvider>()
                          .deletePhoto(member.id, photo.id);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    label: const Text(
                      '삭제',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('닫기'),
                      ),
                      const SizedBox(width: 6),
                      FilledButton(
                        onPressed: () async {
                          await context.read<AlbumProvider>().updatePhotoMemo(
                                member.id,
                                photo.id,
                                memoController.text,
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('저장'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final members = context.watch<AlbumProvider>().members;
    final member = members.firstWhere(
      (m) => m.id == memberId,
      orElse: () => FamilyMember(id: memberId, name: '앨범', photos: []),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${member.name} 앨범 (${member.photos.length})',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFFFFB7D5),
          ),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt, color: Color(0xFFFFB7D5)),
            onPressed: () => _pickPhoto(context, member, ImageSource.camera),
          ),
          IconButton(
            icon: const Icon(Icons.photo_library, color: Color(0xFFFFB7D5)),
            onPressed: () => _pickPhoto(context, member, ImageSource.gallery),
          ),
        ],
      ),
      body: member.photos.isEmpty
          ? const Center(
              child: Text(
                '아직 정리된 사진이 없어요.\n위 아이콘으로 카메라 또는 앨범에서 추가해보세요!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFFFB7D5)),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(14),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemCount: member.photos.length,
              itemBuilder: (context, index) {
                final photo = member.photos[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _openPhotoViewer(context, member, photo),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: const Color(0xFF281838),
                      border: Border.all(
                        color: const Color(0xFFFFB7D5).withOpacity(0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(19),
                            ),
                            child: Image.file(
                              File(photo.path),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                photo.memo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                photo.createdAt,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFFFB7D5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
