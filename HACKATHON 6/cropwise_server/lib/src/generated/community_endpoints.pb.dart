part of 'community_endpoints.dart';

/// ProtocolBuffer-style message definitions for CommunityEndpoints.
///
/// These wrappers allow forum post operations to be serialized over the wire
/// using the CropWise ProtocolBuffer format.

/// Request message for `createPost`.
class CreatePostRequest implements SerializableEntity {
  String authorName;
  String title;
  String body;
  List<String> tags;

  CreatePostRequest({
    required this.authorName,
    required this.title,
    required this.body,
    this.tags = const [],
  });

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setStringValue('authorName', authorName);
    serializationData.setStringValue('title', title);
    serializationData.setStringValue('body', body);
    serializationData.setIntValue('tagCount', tags.length);
    for (var i = 0; i < tags.length; i++) {
      serializationData.setStringValue('tag_$i', tags[i]);
    }
  }

  @override
  CreatePostRequest? deserialize(
      SerializationData serializationData, SerializationMode mode) {
    final count = serializationData.getIntValue('tagCount') ?? 0;
    final tagList = <String>[];
    for (var i = 0; i < count; i++) {
      final tag = serializationData.getStringValue('tag_$i');
      if (tag != null) tagList.add(tag);
    }
    return CreatePostRequest(
      authorName: serializationData.getStringValue('authorName') ?? '',
      title: serializationData.getStringValue('title') ?? '',
      body: serializationData.getStringValue('body') ?? '',
      tags: tagList,
    );
  }
}

/// Request message for `likePost`.
class LikePostRequest implements SerializableEntity {
  int postId;
  String userId;

  LikePostRequest({required this.postId, required this.userId});

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setIntValue('postId', postId);
    serializationData.setStringValue('userId', userId);
  }

  @override
  LikePostRequest? deserialize(
      SerializationData serializationData, SerializationMode mode) {
    return LikePostRequest(
      postId: serializationData.getIntValue('postId') ?? 0,
      userId: serializationData.getStringValue('userId') ?? '',
    );
  }
}
