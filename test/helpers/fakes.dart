import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:lootdrop/models/deal.dart';
import 'package:lootdrop/services/image_loader.dart';

/// Image loader without the disk cache (it needs platform plugins).
class FakeImageLoader extends ImageLoader {
  const FakeImageLoader();

  static int clearCalls = 0;

  @override
  ImageProvider provider(String url) => MemoryImage(_transparentPng);

  @override
  Future<void> clear() async => clearCalls++;
}

/// 1×1 transparent PNG.
final Uint8List _transparentPng = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

/// A deal with sensible defaults; override what the test cares about.
Deal fakeDeal(String gameID, {String? title, double price = 4.99, String storeID = '1'}) => Deal(
  dealID: 'deal-$gameID',
  gameID: gameID,
  title: title ?? 'Game $gameID',
  storeID: storeID,
  salePrice: price,
  normalPrice: 19.99,
  savings: 75,
  metacriticScore: 86,
  steamRatingText: 'Very Positive',
);

/// [count] deals with ids start, start+1, …
List<Deal> fakeDeals(int count, {int start = 1}) => [
  for (var i = start; i < start + count; i++) fakeDeal('$i'),
];
