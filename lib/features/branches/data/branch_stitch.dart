/// Branch details from Google Stitch G24/G25, used as-is: address,
/// weekly timings, photo and Google Maps link.
typedef BranchStitch = ({
  String id,
  String name,
  String address,
  String image,
  String mapsUrl,
  List<(String, List<(String, String)>)> schedule,
});

abstract final class BranchStitchContent {
  static const String phone = '9866513521';

  static BranchStitch? of(String id) {
    for (final BranchStitch b in all) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Stitch order.
  static const List<BranchStitch> all = <BranchStitch>[
    (
      id: 'nallagandla',
      name: 'Nallagandla',
      address: 'Plot No. 23, HUDA Layout, Nallagandla.',
      image: 'assets/stitch/branch_nallagandla.jpg',
      mapsUrl: 'https://www.google.com/maps/place/Saamaveda+music+academy+%E2%80%93Vocal+Violin+Keyboard+AnnamayyaKeerthanalu+Online+Music+Classes+Nallagandla/@17.4760404,78.2975762,4515m/data=!3m1!1e3!4m10!1m2!2m1!1sSaamaveda+Music+Academy+nallagandla+!3m6!1s0x3bcb936ed76c62ab:0x821da90ad2e99d5e!8m2!3d17.4751437!4d78.3071964!15sCiNTYWFtYXZlZGEgTXVzaWMgQWNhZGVteSBuYWxsYWdhbmRsYSIDiAEBkgEMbXVzaWNfc2Nob29s4AEA!16s%2Fg%2F11g0msgb1r?entry=ttu',
      schedule: <(String, List<(String, String)>)>[
        ('THURSDAY', <(String, String)>[('5:00 PM', 'Class timing')]),
        (
          'SATURDAY',
          <(String, String)>[
            ('11:00 AM', 'Vocal & Keyboard'),
            ('12:00 PM', 'Violin'),
          ],
        ),
        ('SUNDAY', <(String, String)>[('2:00 PM', 'Class timing')]),
      ],
    ),
    (
      id: 'kondapur',
      name: 'Kondapur',
      address: 'Kidizens Pre-School, Plot No. 1378, Raja Rajeshwara Nagar, Kondapur.',
      image: 'assets/stitch/branch_kondapur.jpg',
      mapsUrl: 'https://www.google.com/maps/place/KIDIZENS/@17.4707299,78.350675,1221m/data=!3m2!1e3!4b1!4m6!3m5!1s0x3bcb93b6fe08da21:0x8c344ab7b686032a!8m2!3d17.4707248!4d78.3532499!16s%2Fg%2F11lgjsfqrq?entry=ttu',
      schedule: <(String, List<(String, String)>)>[
        (
          'SATURDAY',
          <(String, String)>[('6:45 PM', 'Vocal, Violin & Keyboard')],
        ),
        (
          'SUNDAY',
          <(String, String)>[('10:15 AM', 'Vocal, Violin & Keyboard')],
        ),
      ],
    ),
    (
      id: 'madinaguda',
      name: 'Madinaguda',
      address: 'JOY School, 2nd floor, Manjeera Pipeline Road, Madinaguda.',
      image: 'assets/stitch/branch_madinaguda.jpg',
      mapsUrl: 'https://www.google.com/maps/place/Saamaveda+Music+Academy+%E2%80%93Vocal,+Violin,+Keyboard+%26+Annamayya+Keerthanalu+Online+%26+Offline+Music+Classes/@17.4894384,78.3369872,9030m/data=!3m1!1e3!4m10!1m2!2m1!1sSaamaveda+Music+Academy+near+Madeenaguda,+Telangana!3m6!1s0x3bcb97988724c8e5:0x829645dff562722b!8m2!3d17.4882128!4d78.3493548!15sCjNTYWFtYXZlZGEgTXVzaWMgQWNhZGVteSBuZWFyIE1hZGVlbmFndWRhLCBUZWxhbmdhbmEiA4gBAVo0IjJzYWFtYXZlZGEgbXVzaWMgYWNhZGVteSBuZWFyIG1hZGVlbmFndWRhIHRlbGFuZ2FuYZIBDG11c2ljX3NjaG9vbOABAA!16s%2Fg%2F11g19ppm1c?entry=ttu',
      schedule: <(String, List<(String, String)>)>[
        (
          'SATURDAY',
          <(String, String)>[('5:00 PM', 'Vocal, Violin & Keyboard')],
        ),
        (
          'SUNDAY',
          <(String, String)>[('11:30 AM', 'Vocal, Violin & Keyboard')],
        ),
      ],
    ),
    (
      id: 'miyapur',
      name: 'Miyapur (Mayuri Nagar)',
      address: 'Stars Pre School, Dynamics Colony, Mayuri Nagar, Miyapur.',
      image: 'assets/stitch/branch_miyapur.jpg',
      mapsUrl: 'https://www.google.com/maps/place/Saamaveda+music+academy+%E2%80%93+Vocal+Violin+Keyboard+Annamayya+Keerthanalu+Online+Music+Classes+Miyapur/@17.4981722,78.3369872,9030m/data=!3m1!1e3!4m10!1m2!2m1!1sSaamaveda+Music+Academy+miyapur+mayurinagar!3m6!1s0x3bcb93967a075baf:0x106321c45c2a3d27!8m2!3d17.5081338!4d78.365733!15sCitTYWFtYXZlZGEgTXVzaWMgQWNhZGVteSBtaXlhcHVyIG1heXVyaW5hZ2FyIgOIAQGSAQxtdXNpY19zY2hvb2zgAQA!16s%2Fg%2F11gjgz12xy?entry=ttu',
      schedule: <(String, List<(String, String)>)>[
        (
          'THURSDAY',
          <(String, String)>[('6:30 PM', 'Vocal, Violin & Keyboard')],
        ),
        ('SUNDAY', <(String, String)>[('4:30 PM', 'Vocal, Violin & Keyboard')]),
      ],
    ),
    (
      id: 'gachibowli',
      name: 'Gachibowli',
      address: 'Plot No. 95, Janardana Hills, Lumbini Avenue, Gachibowli.',
      image: 'assets/stitch/branch_gachibowli.jpg',
      mapsUrl: 'https://www.google.com/maps/place/Saamaveda+Music+Academy+%E2%80%93Vocal,+Violin,+Keyboard+%26+Annamayya+Keerthanalu+Online+%26+Offline+Music+Classes/@17.4361835,78.3592498,4516m/data=!3m2!1e3!4b1!4m6!3m5!1s0x3bcb93f111e4f669:0x37c618466c93bee5!8m2!3d17.4361838!4d78.3695281!16s%2Fg%2F11cs42q3t4?entry=ttu',
      schedule: <(String, List<(String, String)>)>[
        (
          'SATURDAY',
          <(String, String)>[
            ('2:00 PM', 'Violin'),
            ('3:00 PM', 'Vocal & Keyboard'),
          ],
        ),
        (
          'SUNDAY',
          <(String, String)>[
            ('8:30 AM', 'Violin'),
            ('9:00 AM', 'Vocal & Keyboard'),
          ],
        ),
      ],
    ),
  ];
}
