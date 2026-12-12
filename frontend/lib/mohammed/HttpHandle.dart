import "Requester.dart";


class HttpHandle {

  static HttpHandle newBuilder() {
    return HttpHandle();
  }

  Requester requester() {
    return Requester();
  }

}