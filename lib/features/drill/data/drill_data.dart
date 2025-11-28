class DrillData {
  static final Map<String, List<String>> checklists = {
    'FIRE': [
      // Latihan Kebakaran (CNM-010)
      'Alarm kebakaran dibunyikan?',
      'Semua kru berkumpul di Muster Station?',
      'Pompa pemadam darurat dicoba & berfungsi?',
      'Selang dan nozzle digelar?',
      'Ventilasi/Blower dimatikan?',
    ],
    'BOAT': [
      // Latihan Sekoci (CNM-011)
      'Alarm sekoci dibunyikan?',
      'Mesin sekoci dites (Start/Stop)?',
      'Dewi-dewi (Davits) berfungsi lancar?',
      'Kru memakai Lifejacket dengan benar?',
      'Komunikasi dengan anjungan lancar?',
    ],
    'MAN_OVERBOARD': [
      // Orang Jatuh ke Laut (CNM-016)
      'Pelampung dilempar ke laut?',
      'Mualim melakukan manuver Williamson Turn?',
      'Tim penolong siap di sekoci?',
    ],
    'OIL_SPILL': [
      // Tumpahan Minyak (SOPEP / CNM-013)
      'Peralatan SOPEP (Sorbent, Sawdust) disiapkan?',
      'Scupper (lubang buang) di dek ditutup?',
      'Komunikasi dengan darat/pelabuhan dites?',
    ],
  };

  static String getLabel(String type) {
    switch (type) {
      case 'FIRE':
        return 'Pemadam Kebakaran';
      case 'BOAT':
        return 'Sekoci Penolong';
      case 'MAN_OVERBOARD':
        return 'Orang Jatuh ke Laut';
      case 'OIL_SPILL':
        return 'Pencemaran Minyak';
      default:
        return type;
    }
  }
}
