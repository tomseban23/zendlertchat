// This is a generated file - do not edit.
//
// Generated from chat.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use sendMessageRequestDescriptor instead')
const SendMessageRequest$json = {
  '1': 'SendMessageRequest',
  '2': [
    {'1': 'content', '3': 1, '4': 1, '5': 9, '10': 'content'},
    {'1': 'senderId', '3': 2, '4': 1, '5': 5, '10': 'senderId'},
    {'1': 'receiverId', '3': 3, '4': 1, '5': 5, '10': 'receiverId'},
    {'1': 'nonce', '3': 4, '4': 1, '5': 9, '10': 'nonce'},
  ],
};

/// Descriptor for `SendMessageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendMessageRequestDescriptor = $convert.base64Decode(
    'ChJTZW5kTWVzc2FnZVJlcXVlc3QSGAoHY29udGVudBgBIAEoCVIHY29udGVudBIaCghzZW5kZX'
    'JJZBgCIAEoBVIIc2VuZGVySWQSHgoKcmVjZWl2ZXJJZBgDIAEoBVIKcmVjZWl2ZXJJZBIUCgVu'
    'b25jZRgEIAEoCVIFbm9uY2U=');

@$core.Deprecated('Use receiveMessagesRequestDescriptor instead')
const ReceiveMessagesRequest$json = {
  '1': 'ReceiveMessagesRequest',
  '2': [
    {'1': 'userId', '3': 1, '4': 1, '5': 5, '10': 'userId'},
  ],
};

/// Descriptor for `ReceiveMessagesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List receiveMessagesRequestDescriptor = $convert.base64Decode(
    'ChZSZWNlaXZlTWVzc2FnZXNSZXF1ZXN0EhYKBnVzZXJJZBgBIAEoBVIGdXNlcklk');

@$core.Deprecated('Use updateStatusRequestDescriptor instead')
const UpdateStatusRequest$json = {
  '1': 'UpdateStatusRequest',
  '2': [
    {'1': 'messageId', '3': 1, '4': 1, '5': 5, '10': 'messageId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `UpdateStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateStatusRequestDescriptor = $convert.base64Decode(
    'ChNVcGRhdGVTdGF0dXNSZXF1ZXN0EhwKCW1lc3NhZ2VJZBgBIAEoBVIJbWVzc2FnZUlkEhYKBn'
    'N0YXR1cxgCIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use messageDescriptor instead')
const Message$json = {
  '1': 'Message',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'content', '3': 2, '4': 1, '5': 9, '10': 'content'},
    {'1': 'senderId', '3': 3, '4': 1, '5': 5, '10': 'senderId'},
    {'1': 'receiverId', '3': 4, '4': 1, '5': 5, '10': 'receiverId'},
    {'1': 'timestamp', '3': 5, '4': 1, '5': 9, '10': 'timestamp'},
    {'1': 'status', '3': 6, '4': 1, '5': 9, '10': 'status'},
    {'1': 'nonce', '3': 7, '4': 1, '5': 9, '10': 'nonce'},
  ],
};

/// Descriptor for `Message`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageDescriptor = $convert.base64Decode(
    'CgdNZXNzYWdlEg4KAmlkGAEgASgFUgJpZBIYCgdjb250ZW50GAIgASgJUgdjb250ZW50EhoKCH'
    'NlbmRlcklkGAMgASgFUghzZW5kZXJJZBIeCgpyZWNlaXZlcklkGAQgASgFUgpyZWNlaXZlcklk'
    'EhwKCXRpbWVzdGFtcBgFIAEoCVIJdGltZXN0YW1wEhYKBnN0YXR1cxgGIAEoCVIGc3RhdHVzEh'
    'QKBW5vbmNlGAcgASgJUgVub25jZQ==');

@$core.Deprecated('Use messageDateLabelDescriptor instead')
const MessageDateLabel$json = {
  '1': 'MessageDateLabel',
  '2': [
    {'1': 'date', '3': 1, '4': 1, '5': 9, '10': 'date'},
  ],
};

/// Descriptor for `MessageDateLabel`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageDateLabelDescriptor = $convert.base64Decode(
    'ChBNZXNzYWdlRGF0ZUxhYmVsEhIKBGRhdGUYASABKAlSBGRhdGU=');

@$core.Deprecated('Use messageHistoryEventDescriptor instead')
const MessageHistoryEvent$json = {
  '1': 'MessageHistoryEvent',
  '2': [
    {'1': 'message', '3': 1, '4': 1, '5': 11, '6': '.chat.Message', '9': 0, '10': 'message'},
    {'1': 'dateLabel', '3': 2, '4': 1, '5': 11, '6': '.chat.MessageDateLabel', '9': 0, '10': 'dateLabel'},
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `MessageHistoryEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageHistoryEventDescriptor = $convert.base64Decode(
    'ChNNZXNzYWdlSGlzdG9yeUV2ZW50EikKB21lc3NhZ2UYASABKAsyDS5jaGF0Lk1lc3NhZ2VIAF'
    'IHbWVzc2FnZRI2CglkYXRlTGFiZWwYAiABKAsyFi5jaGF0Lk1lc3NhZ2VEYXRlTGFiZWxIAFIJ'
    'ZGF0ZUxhYmVsQgcKBWV2ZW50');

@$core.Deprecated('Use clientEventDescriptor instead')
const ClientEvent$json = {
  '1': 'ClientEvent',
  '2': [
    {'1': 'heartbeat', '3': 1, '4': 1, '5': 11, '6': '.chat.Heartbeat', '9': 0, '10': 'heartbeat'},
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `ClientEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clientEventDescriptor = $convert.base64Decode(
    'CgtDbGllbnRFdmVudBIvCgloZWFydGJlYXQYASABKAsyDy5jaGF0LkhlYXJ0YmVhdEgAUgloZW'
    'FydGJlYXRCBwoFZXZlbnQ=');

@$core.Deprecated('Use heartbeatDescriptor instead')
const Heartbeat$json = {
  '1': 'Heartbeat',
  '2': [
    {'1': 'userId', '3': 1, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'timestamp', '3': 2, '4': 1, '5': 9, '10': 'timestamp'},
    {'1': 'activeChatWith', '3': 3, '4': 1, '5': 5, '9': 0, '10': 'activeChatWith', '17': true},
  ],
  '8': [
    {'1': '_activeChatWith'},
  ],
};

/// Descriptor for `Heartbeat`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heartbeatDescriptor = $convert.base64Decode(
    'CglIZWFydGJlYXQSFgoGdXNlcklkGAEgASgFUgZ1c2VySWQSHAoJdGltZXN0YW1wGAIgASgJUg'
    'l0aW1lc3RhbXASKwoOYWN0aXZlQ2hhdFdpdGgYAyABKAVIAFIOYWN0aXZlQ2hhdFdpdGiIAQFC'
    'EQoPX2FjdGl2ZUNoYXRXaXRo');

@$core.Deprecated('Use serverEventDescriptor instead')
const ServerEvent$json = {
  '1': 'ServerEvent',
  '2': [
    {'1': 'message', '3': 1, '4': 1, '5': 11, '6': '.chat.Message', '9': 0, '10': 'message'},
    {'1': 'presence', '3': 2, '4': 1, '5': 11, '6': '.chat.PresenceUpdate', '9': 0, '10': 'presence'},
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `ServerEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverEventDescriptor = $convert.base64Decode(
    'CgtTZXJ2ZXJFdmVudBIpCgdtZXNzYWdlGAEgASgLMg0uY2hhdC5NZXNzYWdlSABSB21lc3NhZ2'
    'USMgoIcHJlc2VuY2UYAiABKAsyFC5jaGF0LlByZXNlbmNlVXBkYXRlSABSCHByZXNlbmNlQgcK'
    'BWV2ZW50');

@$core.Deprecated('Use userDescriptor instead')
const User$json = {
  '1': 'User',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEg4KAmlkGAEgASgFUgJpZBIaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm5hbWU=');

@$core.Deprecated('Use presenceUpdateDescriptor instead')
const PresenceUpdate$json = {
  '1': 'PresenceUpdate',
  '2': [
    {'1': 'users', '3': 1, '4': 3, '5': 11, '6': '.chat.User', '10': 'users'},
  ],
};

/// Descriptor for `PresenceUpdate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List presenceUpdateDescriptor = $convert.base64Decode(
    'Cg5QcmVzZW5jZVVwZGF0ZRIgCgV1c2VycxgBIAMoCzIKLmNoYXQuVXNlclIFdXNlcnM=');

@$core.Deprecated('Use contactRequestDescriptor instead')
const ContactRequest$json = {
  '1': 'ContactRequest',
  '2': [
    {'1': 'userId', '3': 1, '4': 1, '5': 5, '10': 'userId'},
  ],
};

/// Descriptor for `ContactRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contactRequestDescriptor = $convert.base64Decode(
    'Cg5Db250YWN0UmVxdWVzdBIWCgZ1c2VySWQYASABKAVSBnVzZXJJZA==');

@$core.Deprecated('Use contactDescriptor instead')
const Contact$json = {
  '1': 'Contact',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'lastMessage', '3': 3, '4': 1, '5': 9, '10': 'lastMessage'},
    {'1': 'timestamp', '3': 4, '4': 1, '5': 9, '10': 'timestamp'},
  ],
};

/// Descriptor for `Contact`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contactDescriptor = $convert.base64Decode(
    'CgdDb250YWN0Eg4KAmlkGAEgASgFUgJpZBIaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm5hbWUSIA'
    'oLbGFzdE1lc3NhZ2UYAyABKAlSC2xhc3RNZXNzYWdlEhwKCXRpbWVzdGFtcBgEIAEoCVIJdGlt'
    'ZXN0YW1w');

@$core.Deprecated('Use contactListDescriptor instead')
const ContactList$json = {
  '1': 'ContactList',
  '2': [
    {'1': 'contacts', '3': 1, '4': 3, '5': 11, '6': '.chat.Contact', '10': 'contacts'},
  ],
};

/// Descriptor for `ContactList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contactListDescriptor = $convert.base64Decode(
    'CgtDb250YWN0TGlzdBIpCghjb250YWN0cxgBIAMoCzINLmNoYXQuQ29udGFjdFIIY29udGFjdH'
    'M=');

