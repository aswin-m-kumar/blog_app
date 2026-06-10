import 'package:intl/intl.dart';

String formatDateByDMMMMyyyy(DateTime dateTime){
  return DateFormat('d MMM yyyy').format(dateTime);
}