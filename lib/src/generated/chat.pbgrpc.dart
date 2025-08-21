// This is a generated file - do not edit.
//
// Generated from chat.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'chat.pb.dart' as $0;
import 'google/protobuf/empty.pb.dart' as $1;

export 'chat.pb.dart';

@$pb.GrpcServiceName('chat.ChatService')
class ChatServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  ChatServiceClient(super.channel, {super.options, super.interceptors});

  /// Create a message (content must be ciphertext, not plaintext)
  $grpc.ResponseFuture<$1.Empty> sendMessage($0.SendMessageRequest request, {$grpc.CallOptions? options,}) {
    return $createUnaryCall(_$sendMessage, request, options: options);
  }

  /// Stream historical messages with date labels (for initial load)
  $grpc.ResponseStream<$0.MessageHistoryEvent> receiveMessages($0.ReceiveMessagesRequest request, {$grpc.CallOptions? options,}) {
    return $createStreamingCall(_$receiveMessages, $async.Stream.fromIterable([request]), options: options);
  }

  /// Update message status: "sent" | "delivered" | "read"
  $grpc.ResponseFuture<$1.Empty> updateMessageStatus($0.UpdateStatusRequest request, {$grpc.CallOptions? options,}) {
    return $createUnaryCall(_$updateMessageStatus, request, options: options);
  }

  /// Bi-di stream for live messages + presence
  $grpc.ResponseStream<$0.ServerEvent> chatStream($async.Stream<$0.ClientEvent> request, {$grpc.CallOptions? options,}) {
    return $createStreamingCall(_$chatStream, request, options: options);
  }

  /// Recent contacts (like WhatsApp list)
  $grpc.ResponseFuture<$0.ContactList> getContacts($0.ContactRequest request, {$grpc.CallOptions? options,}) {
    return $createUnaryCall(_$getContacts, request, options: options);
  }

    // method descriptors

  static final _$sendMessage = $grpc.ClientMethod<$0.SendMessageRequest, $1.Empty>(
      '/chat.ChatService/SendMessage',
      ($0.SendMessageRequest value) => value.writeToBuffer(),
      $1.Empty.fromBuffer);
  static final _$receiveMessages = $grpc.ClientMethod<$0.ReceiveMessagesRequest, $0.MessageHistoryEvent>(
      '/chat.ChatService/ReceiveMessages',
      ($0.ReceiveMessagesRequest value) => value.writeToBuffer(),
      $0.MessageHistoryEvent.fromBuffer);
  static final _$updateMessageStatus = $grpc.ClientMethod<$0.UpdateStatusRequest, $1.Empty>(
      '/chat.ChatService/UpdateMessageStatus',
      ($0.UpdateStatusRequest value) => value.writeToBuffer(),
      $1.Empty.fromBuffer);
  static final _$chatStream = $grpc.ClientMethod<$0.ClientEvent, $0.ServerEvent>(
      '/chat.ChatService/ChatStream',
      ($0.ClientEvent value) => value.writeToBuffer(),
      $0.ServerEvent.fromBuffer);
  static final _$getContacts = $grpc.ClientMethod<$0.ContactRequest, $0.ContactList>(
      '/chat.ChatService/GetContacts',
      ($0.ContactRequest value) => value.writeToBuffer(),
      $0.ContactList.fromBuffer);
}

@$pb.GrpcServiceName('chat.ChatService')
abstract class ChatServiceBase extends $grpc.Service {
  $core.String get $name => 'chat.ChatService';

  ChatServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.SendMessageRequest, $1.Empty>(
        'SendMessage',
        sendMessage_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SendMessageRequest.fromBuffer(value),
        ($1.Empty value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ReceiveMessagesRequest, $0.MessageHistoryEvent>(
        'ReceiveMessages',
        receiveMessages_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.ReceiveMessagesRequest.fromBuffer(value),
        ($0.MessageHistoryEvent value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.UpdateStatusRequest, $1.Empty>(
        'UpdateMessageStatus',
        updateMessageStatus_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.UpdateStatusRequest.fromBuffer(value),
        ($1.Empty value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ClientEvent, $0.ServerEvent>(
        'ChatStream',
        chatStream,
        true,
        true,
        ($core.List<$core.int> value) => $0.ClientEvent.fromBuffer(value),
        ($0.ServerEvent value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ContactRequest, $0.ContactList>(
        'GetContacts',
        getContacts_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ContactRequest.fromBuffer(value),
        ($0.ContactList value) => value.writeToBuffer()));
  }

  $async.Future<$1.Empty> sendMessage_Pre($grpc.ServiceCall $call, $async.Future<$0.SendMessageRequest> $request) async {
    return sendMessage($call, await $request);
  }

  $async.Future<$1.Empty> sendMessage($grpc.ServiceCall call, $0.SendMessageRequest request);

  $async.Stream<$0.MessageHistoryEvent> receiveMessages_Pre($grpc.ServiceCall $call, $async.Future<$0.ReceiveMessagesRequest> $request) async* {
    yield* receiveMessages($call, await $request);
  }

  $async.Stream<$0.MessageHistoryEvent> receiveMessages($grpc.ServiceCall call, $0.ReceiveMessagesRequest request);

  $async.Future<$1.Empty> updateMessageStatus_Pre($grpc.ServiceCall $call, $async.Future<$0.UpdateStatusRequest> $request) async {
    return updateMessageStatus($call, await $request);
  }

  $async.Future<$1.Empty> updateMessageStatus($grpc.ServiceCall call, $0.UpdateStatusRequest request);

  $async.Stream<$0.ServerEvent> chatStream($grpc.ServiceCall call, $async.Stream<$0.ClientEvent> request);

  $async.Future<$0.ContactList> getContacts_Pre($grpc.ServiceCall $call, $async.Future<$0.ContactRequest> $request) async {
    return getContacts($call, await $request);
  }

  $async.Future<$0.ContactList> getContacts($grpc.ServiceCall call, $0.ContactRequest request);

}
