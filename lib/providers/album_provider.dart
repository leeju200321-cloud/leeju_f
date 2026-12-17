import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/family_album.dart';

class AlbumProvider extends ChangeNotifier {
  static const _storageKey = 'jin_f_family_albums';
  final _uuid = const Uuid();

  List<FamilyMember> _members = [];
  List<FamilyMember> get members => _members;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _members = decoded
          .map((e) => FamilyMember.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      _members = [
        FamilyMember(id: _uuid.v4(), name: '엄마', photos: []),
        FamilyMember(id: _uuid.v4(), name: '아빠', photos: []),
      ];
      await _save();
    }
    notifyListeners();
  }

  Future<void> addMember(String name) async {
    if (name.trim().isEmpty) return;
    _members.add(FamilyMember(id: _uuid.v4(), name: name.trim(), photos: []));
    await _save();
    notifyListeners();
  }

  Future<void> addPhotoToMember(String memberId, String path, String memo) async {
    final idx = _members.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;
    _members[idx].photos.insert(
          0,
          PhotoItem(
            id: _uuid.v4(),
            path: path,
            memo: memo.trim().isEmpty ? '새 사진' : memo.trim(),
            createdAt: DateTime.now().toIso8601String().split('T').first,
          ),
        );
    await _save();
    notifyListeners();
  }

  Future<void> updatePhotoMemo(String memberId, String photoId, String newMemo) async {
    final mIdx = _members.indexWhere((m) => m.id == memberId);
    if (mIdx == -1) return;
    final pIdx = _members[mIdx].photos.indexWhere((p) => p.id == photoId);
    if (pIdx == -1) return;

    final current = _members[mIdx].photos[pIdx];
    _members[mIdx].photos[pIdx] = PhotoItem(
      id: current.id,
      path: current.path,
      memo: newMemo.trim().isEmpty ? '메모 없음' : newMemo.trim(),
      createdAt: current.createdAt,
    );
    await _save();
    notifyListeners();
  }

  Future<void> deletePhoto(String memberId, String photoId) async {
    final mIdx = _members.indexWhere((m) => m.id == memberId);
    if (mIdx == -1) return;
    _members[mIdx].photos.removeWhere((p) => p.id == photoId);
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_members.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
