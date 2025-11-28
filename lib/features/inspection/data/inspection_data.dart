class InspectionData {
  // Template untuk DECK (CNM-020)
  static final Map<String, dynamic> deckTemplate = {
    "sections": [
      {
        "title": "1. KONDISI UMUM",
        "items": [
          {"question": "Lambung: Bebas dari kerusakan?", "type": "checkbox"},
          {"question": "Lambung: Kondisi Cat?", "type": "text"},
          {"question": "Deck: Bebas dari minyak?", "type": "checkbox"},
          {
            "question": "Tangki: Pipa & Sambungan tidak bocor?",
            "type": "checkbox",
          },
          {
            "question": "Akomodasi: Lorong bersih & kering?",
            "type": "checkbox",
          },
        ],
      },
      {
        "title": "2. PERALATAN MOORING",
        "items": [
          {
            "question": "Windlass: Brake bands kondisi baik?",
            "type": "checkbox",
          },
          {"question": "Tali Temali: Kondisi baik?", "type": "checkbox"},
          {"question": "Jangkar: Kondisi rantai baik?", "type": "checkbox"},
        ],
      },
      {
        "title": "3. ALAT KESELAMATAN",
        "items": [
          {"question": "Sekoci: Mesin bisa start?", "type": "checkbox"},
          {"question": "Lifebuoy: Jumlah lengkap?", "type": "checkbox"},
          {"question": "Pemadam: Expired date valid?", "type": "checkbox"},
        ],
      },
    ],
  };

  // Template untuk ENGINE (CNM-021)
  static final Map<String, dynamic> engineTemplate = {
    "sections": [
      {
        "title": "1. KONDISI UMUM",
        "items": [
          {"question": "Ruang Mesin: Bebas minyak di got?", "type": "checkbox"},
          {"question": "Penerangan: Semua lampu nyala?", "type": "checkbox"},
          {"question": "Ventilasi: Blower berfungsi?", "type": "checkbox"},
        ],
      },
      {
        "title": "2. MESIN INDUK",
        "items": [
          {"question": "Tidak ada kebocoran oli/air?", "type": "checkbox"},
          {"question": "Alarm system berfungsi?", "type": "checkbox"},
          {"question": "Emergency Stop dites?", "type": "checkbox"},
        ],
      },
      {
        "title": "3. GENERATOR (AUX ENGINE)",
        "items": [
          {"question": "Running test normal?", "type": "checkbox"},
          {"question": "Governor bekerja baik?", "type": "checkbox"},
        ],
      },
    ],
  };
}
