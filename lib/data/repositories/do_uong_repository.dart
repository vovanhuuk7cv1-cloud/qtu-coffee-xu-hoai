import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qtu_coffee/data/models/do_uong.dart';
import 'package:qtu_coffee/data/services/quay_gia_lap.dart';

/// Hợp đồng (interface): ViewModel chỉ biết đến lớp này, không cần biết dữ
/// liệu đến từ đâu.
abstract interface class DoUongRepository {
  Future<List<DoUong>> layThucDon();
}

class GiaLapDoUongRepository implements DoUongRepository {
  GiaLapDoUongRepository(this._quay);
  final QuayGiaLap _quay;

  @override
  Future<List<DoUong>> layThucDon() => _quay.layThucDon();
}

/// Đọc thực đơn từ collection doUong. Khi mất mạng, Firestore tự trả về dữ
/// liệu đã lưu đệm trên máy.
class FirestoreDoUongRepository implements DoUongRepository {
  FirestoreDoUongRepository(this._db);
  final FirebaseFirestore _db;

  @override
  Future<List<DoUong>> layThucDon() async {
    final kq = await _db.collection('doUong').get();
    if (kq.docs.isEmpty && kq.metadata.isFromCache) {
      throw Exception('Mất mạng và chưa có thực đơn lưu đệm');
    }
    return kq.docs
        .map((tl) => DoUong.fromJson({...tl.data(), 'id': tl.id}))
        .toList();
  }
}
