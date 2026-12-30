class RevisionStats {
  const RevisionStats({required this.remembered, required this.forgotten});

  final int remembered;
  final int forgotten;

  int get reviewedToday => remembered + forgotten;
}
