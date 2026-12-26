import 'package:serverpod/serverpod.dart';

part 'community_endpoints.pb.dart';
part 'community_endpoints.pbserver.dart';

class CommunityPost {
  int? id;
  String authorName;
  String authorVillage;
  String title;
  String content;
  String cropTag;
  int likes;
  bool pinned;
  String createdAt;

  CommunityPost({
    this.id,
    required this.authorName,
    required this.authorVillage,
    required this.title,
    required this.content,
    required this.cropTag,
    this.likes = 0,
    this.pinned = false,
    required this.createdAt,
  });
}

class CommunityEndpoints extends Endpoint {
  final List<CommunityPost> _posts = [
    CommunityPost(
      authorName: 'Ramesh Kumar', authorVillage: 'Gwalior',
      title: 'Wheat yield tips for Rabi season',
      content: 'I increased my wheat yield by 20% last season by applying zinc sulphate at the crown root initiation stage. Highly recommend!',
      cropTag: 'Wheat', likes: 24, pinned: true, createdAt: '2026-01-10',
    ),
    CommunityPost(
      authorName: 'Sunita Devi', authorVillage: 'Indore',
      title: 'Soybean pest management — natural approach',
      content: 'Used neem oil spray every 15 days. Great results against aphids without chemical pesticides.',
      cropTag: 'Soybean', likes: 18, pinned: true, createdAt: '2026-01-08',
    ),
    CommunityPost(
      authorName: 'Mohan Lal', authorVillage: 'Bhopal',
      title: 'Best mandi for chickpea in MP',
      content: 'Indore mandi gives 3-5% better rates for chickpea compared to Bhopal. Transport cost is worth it.',
      cropTag: 'Chickpea', likes: 31, pinned: false, createdAt: '2026-01-12',
    ),
    CommunityPost(
      authorName: 'Kavita Sharma', authorVillage: 'Gwalior',
      title: 'Mustard drip irrigation results',
      content: 'Tried drip for 1 acre of mustard. Water usage down 40%, yield up 15%. ROI in 1 season.',
      cropTag: 'Mustard', likes: 42, pinned: true, createdAt: '2026-01-05',
    ),
    CommunityPost(
      authorName: 'Arjun Singh', authorVillage: 'Khandwa',
      title: 'Cotton picking labor shortage solution',
      content: 'Coordinated with 5 neighboring farms for shared labor during picking season. Reduced costs by 25%.',
      cropTag: 'Cotton', likes: 15, pinned: false, createdAt: '2026-01-14',
    ),
    CommunityPost(
      authorName: 'Priya Patel', authorVillage: 'Nashik',
      title: 'Onion storage tips for better prices',
      content: 'Proper curing before storage doubled my storage life. Got double the price in March vs January.',
      cropTag: 'Onion', likes: 27, pinned: false, createdAt: '2026-01-11',
    ),
    CommunityPost(
      authorName: 'Dinesh Yadav', authorVillage: 'Agra',
      title: 'Potato seed selection guide',
      content: 'Always buy certified seeds from authorized dealers. Saved me from a devastating viral infection last year.',
      cropTag: 'Potato', likes: 19, pinned: false, createdAt: '2026-01-09',
    ),
    CommunityPost(
      authorName: 'Geeta Bai', authorVillage: 'Gwalior',
      title: 'Sugarcane variety recommendation',
      content: 'Co 86032 has given consistent yields of 350+ quintal/acre in our area. Disease resistant too.',
      cropTag: 'Sugarcane', likes: 33, pinned: true, createdAt: '2026-01-07',
    ),
    CommunityPost(
      authorName: 'Vijay Singh', authorVillage: 'Indore',
      title: 'Kharif planning for 2026',
      content: 'Based on weather forecasts, planning soybean this season. Shared my full field preparation plan.',
      cropTag: 'Soybean', likes: 12, pinned: false, createdAt: '2026-01-15',
    ),
    CommunityPost(
      authorName: 'Meera Kushwah', authorVillage: 'Bhopal',
      title: 'Rice nursery management tips',
      content: 'Key is to maintain proper water level (2-3cm) and use recommended seed rate of 20kg/acre.',
      cropTag: 'Rice', likes: 21, pinned: false, createdAt: '2026-01-13',
    ),
  ];

  final Map<int, Set<int>> _likesByUser = {};

  Future<List<CommunityPost>> listPosts(Session session, {String? cropTag, bool pinnedOnly = false}) async {
    var results = _posts;
    if (pinnedOnly) results = results.where((p) => p.pinned).toList();
    if (cropTag != null && cropTag.isNotEmpty) results = results.where((p) => p.cropTag.toLowerCase() == cropTag.toLowerCase()).toList();
    results.sort((a, b) {
      if (a.pinned && !b.pinned) return -1;
      if (!a.pinned && b.pinned) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return results;
  }

  Future<CommunityPost?> getPost(Session session, int id) async {
    if (id < 0 || id >= _posts.length) return null;
    return _posts[id];
  }

  Future<CommunityPost> createPost(
    Session session, {
    required String authorName,
    required String authorVillage,
    required String title,
    required String content,
    required String cropTag,
  }) async {
    final post = CommunityPost(
      authorName: authorName,
      authorVillage: authorVillage,
      title: title,
      content: content,
      cropTag: cropTag,
      likes: 0,
      pinned: false,
      createdAt: DateTime.now().toIso8601String().split('T').first,
    );
    _posts.insert(0, post);
    return post;
  }

  Future<CommunityPost> likePost(Session session, int postId, int userId) async {
    if (postId < 0 || postId >= _posts.length) throw Exception('Post not found');
    final post = _posts[postId];
    _likesByUser.putIfAbsent(userId, () => <int>{});
    if (_likesByUser[userId]!.contains(postId)) {
      _likesByUser[userId]!.remove(postId);
      post.likes = (post.likes - 1).clamp(0, 99999);
    } else {
      _likesByUser[userId]!.add(postId);
      post.likes++;
    }
    return post;
  }

  Future<List<String>> getAvailableCropTags(Session session) async {
    final tags = _posts.map((p) => p.cropTag).toSet().toList()..sort();
    return tags;
  }

  Future<Map<String, int>> getCommunityStats(Session session) async {
    return {
      'totalPosts': _posts.length,
      'totalLikes': _posts.fold(0, (sum, p) => sum + p.likes),
      'pinnedPosts': _posts.where((p) => p.pinned).length,
    };
  }
}
