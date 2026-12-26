part of 'community_endpoints.dart';

// Server-side bridge code for CommunityEndpoints.

/// Returns a JSON-encoded representation of a [ForumPost].
String encodeForumPost(ForumPost post) => jsonEncode(post.toJson());

/// Decodes a [ForumPost] from a JSON string.
ForumPost decodeForumPost(String jsonStr) =>
    ForumPost.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);

/// Registers the community endpoint on a Serverpod [Server].
void registerCommunityEndpoint(Server server) {
  server.addEndpoint(CommunityEndpoints());
}
