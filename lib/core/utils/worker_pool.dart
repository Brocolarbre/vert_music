import 'dart:async';
import 'dart:isolate';

class WorkerPool {
  final int size;
  final Duration idleTimeout;
  final List<_Worker> _workers = [];

  bool _disposed = false;

  WorkerPool({this.size = 2, this.idleTimeout = const Duration(seconds: 30)});

  Future<R> run<P, R>(FutureOr<R> Function(P argument) task, P argument) {
    if (_disposed) return Future.error(StateError('Cannot run a task on a disposed worker pool.'));

    return _pickWorker().run(task, argument);
  }

  void dispose() {
    if (_disposed) return;

    _disposed = true;

    for (final worker in _workers) {
      worker.close();
    }

    _workers.clear();
  }

  _Worker _pickWorker() {
    _workers.removeWhere((worker) => worker.isClosed);

    _Worker? mostRelevantWorker;

    for (final worker in _workers) {
      if (mostRelevantWorker == null || worker.load < mostRelevantWorker.load) {
        mostRelevantWorker = worker;
      }
    }

    if (mostRelevantWorker != null && mostRelevantWorker.load == 0) {
      return mostRelevantWorker;
    }

    if (_workers.length < size) {
      final worker = _Worker(idleTimeout);
      _workers.add(worker);

      return worker;
    }

    return mostRelevantWorker!;
  }
}

class _Worker {
  final ReceivePort _receivePort = ReceivePort();
  final Map<int, Completer<Object?>> _pending = {};
  final Duration idleTimeout;

  late final Future<void> _ready;

  Isolate? _isolate;
  SendPort? _sendPort;

  int _nextTaskId = 0;
  bool _closed = false;
  Timer? _idleTimer;
  int _inFlight = 0;

  _Worker(this.idleTimeout) {
    _ready = _start();

    _receivePort.listen((data) {
      final response = data as List<Object?>;

      final taskId = response[0] as int;
      final status = response[1] as bool;

      final completer = _pending.remove(taskId);
      if (completer == null) return;

      if (status) {
        final result = response[2];
        completer.complete(result);
      } else {
        final error = response[2] as String;
        final stackTrace = response[3] as String;
        completer.completeError(WorkerException(error, stackTrace));
      }

      if (_pending.isEmpty) {
        _scheduleIdleClose();
      }
    });
  }

  int get load => _inFlight;
  bool get isClosed => _closed;

  Future<R> run<P, R>(FutureOr<R> Function(P argument) task, P argument) async {
    _inFlight++;

    try {
      await _ready;

      if (_closed) throw StateError('Worker has been closed.');

      _idleTimer?.cancel();

      final taskId = _nextTaskId++;
      final completer = Completer<Object?>();

      _pending[taskId] = completer;

      _sendPort!.send([taskId, task, argument]);
      return await completer.future as R;
    } finally {
      _inFlight--;
    }
  }

  void close() {
    if (_closed) return;

    _closed = true;

    _isolate?.kill(priority: Isolate.immediate);
    _receivePort.close();

    for (final completer in _pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('Worker has been closed.'));
      }
    }

    _pending.clear();
  }

  Future<void> _start() async {
    final handshake = ReceivePort();

    try {
      final isolate = await Isolate.spawn(_Worker._setup, [handshake.sendPort, _receivePort.sendPort]);

      if (_closed) {
        isolate.kill(priority: Isolate.immediate);
        return;
      }

      _isolate = isolate;

      final workerSendPort = await handshake.first as SendPort;

      if (_closed) {
        isolate.kill(priority: Isolate.immediate);
        return;
      }

      _sendPort = workerSendPort;
    } catch (_) {
      close();
      rethrow;
    } finally {
      handshake.close();
    }
  }

  void _scheduleIdleClose() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleTimeout, () {
      if (_inFlight == 0) close();
    });
  }

  static void _setup(List<SendPort> ports) {
    final receivePort = ReceivePort();
    ports[0].send(receivePort.sendPort);

    receivePort.listen((data) async {
      final message = data as List<Object?>;

      final taskId = message[0] as int;
      final task = message[1] as Function;
      final argument = message[2];

      try {
        final result = await Function.apply(task, [argument]);
        ports[1].send([taskId, true, result]);
      } catch (error, stackTrace) {
        ports[1].send([taskId, false, error.toString(), stackTrace.toString()]);
      }
    });
  }
}

class WorkerException implements Exception {
  final String message;
  final String stackTrace;

  const WorkerException(this.message, this.stackTrace);

  @override
  String toString() => 'WorkerException: $message\n$stackTrace';
}