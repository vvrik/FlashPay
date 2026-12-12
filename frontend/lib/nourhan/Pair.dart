
@deprecated
class Pair<F, S> {
  final F first;
  final S second;

  const Pair({required this.first, required this.second});

  static Pair<F, S> of<F, S>(F f, S s) => Pair(first: f, second: s);
}