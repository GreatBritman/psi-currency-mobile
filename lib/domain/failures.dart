/// Причина, по которой данные не получены.
sealed class RatesFailure implements Exception {
  const RatesFailure(this.message);

  final String message;
}

class NoConnection extends RatesFailure {
  const NoConnection([super.message = 'Нет связи с сервером банка.']);
}

/// Банк не публиковал курс на запрошенный день.
class NotPublished extends RatesFailure {
  const NotPublished([super.message = 'Курс на этот день не опубликован.']);
}

class MalformedResponse extends RatesFailure {
  const MalformedResponse([super.message = 'Сервер банка прислал некорректные данные.']);
}
