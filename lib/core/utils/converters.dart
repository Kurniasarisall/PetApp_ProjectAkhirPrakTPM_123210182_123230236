class Converters {
  // Mata uang
  static double idrToUsd(double idr) {
    return idr / 15000;
  }

  static double usdToIdr(double usd) {
    return usd * 15000;
  }

  // Waktu sederhana (dummy)
  static String convertTime(String time, String zone) {
    if (zone == "WIB") {
      return time;
    } else if (zone == "WITA") {
      return "$time +1 jam";
    } else if (zone == "London") {
      return "$time -7 jam";
    } else {
      return time;
    }
  }
}
