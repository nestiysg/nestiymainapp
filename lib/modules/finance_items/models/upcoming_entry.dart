import '../models/finance_item_model.dart';
import '../models/upcoming_occurrence.dart';

/// One row in the "Upcoming" section — either a real, future-dated
/// [FinanceItemModel] (has its own doc, so it's editable/deletable) or
/// a projected [UpcomingOccurrence] from a recurring rule (no doc
/// behind it, view-only). Lets the list merge and sort both by date
/// without the page needing to know which kind each entry is until
/// it's time to pick a row widget.
sealed class UpcomingEntry {
  DateTime get date;
}

class UpcomingEntryItem extends UpcomingEntry {
  UpcomingEntryItem(this.item);

  final FinanceItemModel item;

  @override
  DateTime get date => item.date;
}

class UpcomingEntryOccurrence extends UpcomingEntry {
  UpcomingEntryOccurrence(this.occurrence);

  final UpcomingOccurrence occurrence;

  @override
  DateTime get date => occurrence.date;
}
