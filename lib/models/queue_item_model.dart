enum QueueStatus { nowServing, next, waiting }

class QueueItemModel {
  final String tokenNumber;
  final int guests;
  final QueueStatus status;
  final String estimatedWait;

  QueueItemModel({
    required this.tokenNumber,
    required this.guests,
    required this.status,
    required this.estimatedWait,
  });
}
