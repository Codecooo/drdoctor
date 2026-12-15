Container(
    width: 824,
    height: 2238,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: const Color(0xFFF5EDDD)),
    child: Stack(
        children: [
            Container(
                width: double.infinity,
                height: 114,
                padding: const EdgeInsets.only(top: 35, left: 52),
                child: Stack(
                    children: [
                        Text(
                            'Strategy',
                            style: TextStyle(
                                color: const Color(0xFF181818),
                                fontSize: 42,
                                fontFamily: 'Outfit',
                                fontWeight: FontWeight.w700,
                            ),
                        ),
                        Positioned(
                            left: 52,
                            top: 88,
                            child: Container(
                                width: 252,
                                height: 4,
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        Container(
                                            width: 84,
                                            height: 4,
                                            decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                                        ),
                                        Container(
                                            width: 84,
                                            height: 4,
                                            decoration: BoxDecoration(color: const Color(0xFF802521)),
                                        ),
                                        Container(
                                            width: 84,
                                            height: 4,
                                            decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                padding: const EdgeInsets.only(
                    top: 32,
                    left: 52,
                    right: 52,
                    bottom: 48,
                ),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 40,
                    children: [
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 22,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 9,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                'OPERATION RECORD',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF802521),
                                                                    fontSize: 20,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w700,
                                                                    letterSpacing: 1.50,
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFEBE1CE),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 2,
                                                                            color: const Color(0xFFBA8530),
                                                                        ),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                        Text(
                                                                            'PUBLIC',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF423F37),
                                                                                fontSize: 17,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                                letterSpacing: 0.90,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                SizedBox(
                                                    width: 720,
                                                    child: Text(
                                                        'EA-EX-8 · Relay Practice',
                                                        style: TextStyle(
                                                            color: const Color(0xFF181818),
                                                            fontSize: 54,
                                                            fontFamily: 'Outfit',
                                                            fontWeight: FontWeight.w700,
                                                        ),
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 11,
                                                        children: [
                                                            Text(
                                                                'ChaYoon',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 24,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                            Text(
                                                                '·  Global  ·  Published 2 days ago',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF423F37),
                                                                    fontSize: 22,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        height: 405,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: ShapeDecoration(
                                            color: const Color(0xFF1A1717),
                                            shape: RoundedRectangleBorder(
                                                side: BorderSide(
                                                    width: 2,
                                                    color: const Color(0xFFBA8530),
                                                ),
                                            ),
                                        ),
                                        child: Stack(
                                            children: [
                                                Positioned(
                                                    left: 52,
                                                    top: 0,
                                                    child: Container(
                                                        width: 616,
                                                        height: 405,
                                                        decoration: BoxDecoration(
                                                            image: DecorationImage(
                                                                image: NetworkImage("https://placehold.co/616x405"),
                                                                fit: BoxFit.fill,
                                                            ),
                                                        ),
                                                    ),
                                                ),
                                                Positioned(
                                                    left: 0,
                                                    top: 0,
                                                    child: Container(
                                                        width: 720,
                                                        height: 405,
                                                        decoration: BoxDecoration(color: const Color(0x3F161212)),
                                                    ),
                                                ),
                                                Positioned(
                                                    left: 14,
                                                    top: 14,
                                                    child: Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: ShapeDecoration(
                                                            color: const Color(0xEA181515),
                                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                                        ),
                                                        child: Row(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                            spacing: 8,
                                                            children: [
                                                                Container(
                                                                    width: 28,
                                                                    height: 20,
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: BoxDecoration(),
                                                                    child: Stack(),
                                                                ),
                                                                Text(
                                                                    'YouTube',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFFF5EDDD),
                                                                        fontSize: 22,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w700,
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                    ),
                                                ),
                                                Positioned(
                                                    left: 312,
                                                    top: 158,
                                                    child: Container(
                                                        width: 96,
                                                        height: 68,
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                        child: Stack(),
                                                    ),
                                                ),
                                                Positioned(
                                                    left: 0,
                                                    top: 341,
                                                    child: Container(
                                                        width: 720,
                                                        height: 64,
                                                        padding: const EdgeInsets.only(top: 10, left: 16, right: 16),
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(color: const Color(0xEF181515)),
                                                        child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            spacing: 8,
                                                            children: [
                                                                Container(
                                                                    width: double.infinity,
                                                                    height: 3,
                                                                    decoration: BoxDecoration(color: const Color(0xFFAAA19A)),
                                                                ),
                                                                Container(
                                                                    width: double.infinity,
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: BoxDecoration(),
                                                                    child: Row(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                                        children: [
                                                                            Container(
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: BoxDecoration(),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                                    spacing: 16,
                                                                                    children: [
                                                                                        Container(
                                                                                            width: 22,
                                                                                            height: 22,
                                                                                            clipBehavior: Clip.antiAlias,
                                                                                            decoration: BoxDecoration(),
                                                                                            child: Stack(),
                                                                                        ),
                                                                                        Container(
                                                                                            width: 22,
                                                                                            height: 22,
                                                                                            clipBehavior: Clip.antiAlias,
                                                                                            decoration: BoxDecoration(),
                                                                                            child: Stack(),
                                                                                        ),
                                                                                        Text(
                                                                                            '0:00 / 3:42',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFFF5EDDD),
                                                                                                fontSize: 19,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w400,
                                                                                            ),
                                                                                        ),
                                                                                    ],
                                                                                ),
                                                                            ),
                                                                            Container(
                                                                                width: 24,
                                                                                height: 24,
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: BoxDecoration(),
                                                                                child: Stack(),
                                                                            ),
                                                                        ],
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 22,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 8,
                                            children: [
                                                Text(
                                                    'Description',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 36,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                SizedBox(
                                                    width: 720,
                                                    child: Text(
                                                        'Start with Myrtle to build DP. Use Texas to cover the first rush, then swap in Amiya for the armored wave. The showcase follows the order of each swap.',
                                                        style: TextStyle(
                                                            color: const Color(0xFF181818),
                                                            fontSize: 24,
                                                            fontFamily: 'Inter',
                                                            fontWeight: FontWeight.w400,
                                                        ),
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 16,
                                            children: [
                                                Container(
                                                    width: 352,
                                                    height: 72,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFF5EDDD),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 3,
                                                                color: const Color(0xFFB3643B),
                                                            ),
                                                            borderRadius: BorderRadius.circular(8),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 12,
                                                        children: [
                                                            Container(
                                                                width: 30,
                                                                height: 30,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Stack(),
                                                            ),
                                                            Text(
                                                                'Star',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 26,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFEBE1CE),
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                        Text(
                                                                            '24',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 20,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: 352,
                                                    height: 72,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFF5C7F70),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 2,
                                                                color: const Color(0xFFBA8530),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 12,
                                                        children: [
                                                            Container(
                                                                width: 30,
                                                                height: 30,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Stack(),
                                                            ),
                                                            Text(
                                                                'Fork',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 26,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFF5EDDD),
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                        Text(
                                                                            '1',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 20,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 24,
                                            children: [
                                                Expanded(
                                                    child: Container(
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                        child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            spacing: 10,
                                                            children: [
                                                                Text(
                                                                    'Operators Involved',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF181818),
                                                                        fontSize: 29,
                                                                        fontFamily: 'Outfit',
                                                                        fontWeight: FontWeight.w700,
                                                                    ),
                                                                ),
                                                                Container(
                                                                    width: double.infinity,
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: BoxDecoration(),
                                                                    child: Row(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        spacing: 8,
                                                                        children: [
                                                                            Container(
                                                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: ShapeDecoration(
                                                                                    color: const Color(0xFFEBE1CE),
                                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                                                ),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                        Text(
                                                                                            'Texas',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 21,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w700,
                                                                                            ),
                                                                                        ),
                                                                                    ],
                                                                                ),
                                                                            ),
                                                                            Container(
                                                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: ShapeDecoration(
                                                                                    color: const Color(0xFFEBE1CE),
                                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                                                ),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                        Text(
                                                                                            'Myrtle',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 21,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w700,
                                                                                            ),
                                                                                        ),
                                                                                    ],
                                                                                ),
                                                                            ),
                                                                            Container(
                                                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: ShapeDecoration(
                                                                                    color: const Color(0xFFEBE1CE),
                                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                                                ),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                        Text(
                                                                                            'Amiya',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 21,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w700,
                                                                                            ),
                                                                                        ),
                                                                                    ],
                                                                                ),
                                                                            ),
                                                                        ],
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                    ),
                                                ),
                                                Container(
                                                    width: 246,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 10,
                                                        children: [
                                                            Text(
                                                                'Tags',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 29,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                            Container(
                                                                width: double.infinity,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Container(
                                                                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFD9A441),
                                                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                children: [
                                                                                    Text(
                                                                                        '1P Relay',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF181818),
                                                                                            fontSize: 21,
                                                                                            fontFamily: 'Inter',
                                                                                            fontWeight: FontWeight.w700,
                                                                                        ),
                                                                                    ),
                                                                                ],
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFD9A441),
                                                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                children: [
                                                                                    Text(
                                                                                        'No Hit',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF181818),
                                                                                            fontSize: 21,
                                                                                            fontFamily: 'Inter',
                                                                                            fontWeight: FontWeight.w700,
                                                                                        ),
                                                                                    ),
                                                                                ],
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 18,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 5,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                'Comments',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 38,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                            Text(
                                                                '2 comments',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF423F37),
                                                                    fontSize: 21,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: 252,
                                                    height: 4,
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                            Container(
                                                                width: 84,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                                                            ),
                                                            Container(
                                                                width: 84,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFF802521)),
                                                            ),
                                                            Container(
                                                                width: 84,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 12,
                                            children: [
                                                Expanded(
                                                    child: Container(
                                                        height: 72,
                                                        padding: const EdgeInsets.only(left: 22),
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: ShapeDecoration(
                                                            color: const Color(0xFFF5EDDD),
                                                            shape: RoundedRectangleBorder(
                                                                side: BorderSide(
                                                                    width: 5,
                                                                    color: const Color(0xFFB3643B),
                                                                ),
                                                                borderRadius: BorderRadius.circular(9),
                                                            ),
                                                        ),
                                                        child: Row(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                            children: [
                                                                Text(
                                                                    'Add a comment…',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF6C665C),
                                                                        fontSize: 23,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w400,
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                    ),
                                                ),
                                                Container(
                                                    width: 156,
                                                    height: 72,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFF5C7F70),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 2,
                                                                color: const Color(0xFFBA8530),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                'Post',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 24,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: ShapeDecoration(
                                            color: const Color(0xFFEBE1CE),
                                            shape: RoundedRectangleBorder(
                                                side: BorderSide(
                                                    width: 2,
                                                    color: const Color(0xFFDACAAF),
                                                ),
                                            ),
                                        ),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 16),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 7,
                                                        children: [
                                                            Container(
                                                                width: double.infinity,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    children: [
                                                                        Text(
                                                                            'MossTactics',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 23,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Text(
                                                                            '1 day ago',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF423F37),
                                                                                fontSize: 19,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w400,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            SizedBox(
                                                                width: 674,
                                                                child: Text(
                                                                    'The early Myrtle deploy made the first wave much easier.',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF181818),
                                                                        fontSize: 22,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w400,
                                                                    ),
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    height: 2,
                                                    decoration: BoxDecoration(color: const Color(0xFFDACAAF)),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 16),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 7,
                                                        children: [
                                                            Container(
                                                                width: double.infinity,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    children: [
                                                                        Text(
                                                                            'LapplandMain',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 23,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Text(
                                                                            '6 hours ago',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF423F37),
                                                                                fontSize: 19,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w400,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            SizedBox(
                                                                width: 674,
                                                                child: Text(
                                                                    'I held Texas until the second wave on my run. That still worked.',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF181818),
                                                                        fontSize: 22,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w400,
                                                                    ),
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 18,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 5,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                'Related Strategies',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 38,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: 252,
                                                    height: 4,
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                            Container(
                                                                width: 84,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                                                            ),
                                                            Container(
                                                                width: 84,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFF802521)),
                                                            ),
                                                            Container(
                                                                width: 84,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        height: 144,
                                        padding: const EdgeInsets.only(right: 18),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 18,
                                            children: [
                                                Container(
                                                    width: 220,
                                                    height: 144,
                                                    decoration: BoxDecoration(
                                                        image: DecorationImage(
                                                            image: NetworkImage("https://placehold.co/220x144"),
                                                            fit: BoxFit.fill,
                                                        ),
                                                    ),
                                                ),
                                                Expanded(
                                                    child: Container(
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                        child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            spacing: 7,
                                                            children: [
                                                                SizedBox(
                                                                    width: 420,
                                                                    child: Text(
                                                                        'A Very Cool 1P Relay Clear',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF181818),
                                                                            fontSize: 25,
                                                                            fontFamily: 'Inter',
                                                                            fontWeight: FontWeight.w700,
                                                                        ),
                                                                    ),
                                                                ),
                                                                Text(
                                                                    'ChaYoon  ·  EA-EX-8  ·  100 stars',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF423F37),
                                                                        fontSize: 20,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w400,
                                                                    ),
                                                                ),
                                                                Container(
                                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: ShapeDecoration(
                                                                        color: const Color(0xFFD9A441),
                                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                                                    ),
                                                                    child: Row(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        children: [
                                                                            Text(
                                                                                '1P Relay',
                                                                                style: TextStyle(
                                                                                    color: const Color(0xFF181818),
                                                                                    fontSize: 18,
                                                                                    fontFamily: 'Inter',
                                                                                    fontWeight: FontWeight.w700,
                                                                                ),
                                                                            ),
                                                                        ],
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                    ),
                                                ),
                                                Container(
                                                    width: 26,
                                                    height: 26,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Stack(),
                                                ),
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 18,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 5,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                'Forks of This Plan',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 38,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                            Text(
                                                                '1 public fork',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF423F37),
                                                                    fontSize: 21,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: 252,
                                                    height: 4,
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                            Container(
                                                                width: 84,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                                                            ),
                                                            Container(
                                                                width: 84,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFF802521)),
                                                            ),
                                                            Container(
                                                                width: 84,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        height: 144,
                                        padding: const EdgeInsets.only(left: 20, right: 18),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: ShapeDecoration(
                                            color: const Color(0xFFEBE1CE),
                                            shape: RoundedRectangleBorder(
                                                side: BorderSide(
                                                    width: 2,
                                                    color: const Color(0xFFBA8530),
                                                ),
                                            ),
                                        ),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 18,
                                            children: [
                                                Container(
                                                    width: 62,
                                                    height: 62,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFF5EDDD),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 2,
                                                                color: const Color(0xFFBA8530),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Container(
                                                                width: 38,
                                                                height: 38,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Stack(),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Expanded(
                                                    child: Container(
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                        child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            spacing: 6,
                                                            children: [
                                                                Text(
                                                                    'EA-EX-8 · Low-Rarity Relay',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF181818),
                                                                        fontSize: 25,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w700,
                                                                    ),
                                                                ),
                                                                Text(
                                                                    'MossTactics  ·  6 stars',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF423F37),
                                                                        fontSize: 20,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w400,
                                                                    ),
                                                                ),
                                                                SizedBox(
                                                                    width: 554,
                                                                    child: Text(
                                                                        'Forked from EA-EX-8 · Relay Practice',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF802521),
                                                                            fontSize: 20,
                                                                            fontFamily: 'Inter',
                                                                            fontWeight: FontWeight.w400,
                                                                        ),
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                    ),
                                                ),
                                                Container(
                                                    width: 26,
                                                    height: 26,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Stack(),
                                                ),
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(color: const Color(0xFFE7D3C9)),
                child: Stack(
                    children: [
                        Positioned(
                            left: 8,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 41,
                                            top: 13,
                                            child: Container(
                                                width: 56,
                                                height: 62,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 35.50,
                                            top: 84,
                                            child: Text(
                                                'Home',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 176,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 31,
                                            top: 7,
                                            child: Container(
                                                width: 76,
                                                height: 74,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 26,
                                            top: 89,
                                            child: Text(
                                                'Planner',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 343,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 49,
                                            top: 10,
                                            child: Container(
                                                width: 40,
                                                height: 74,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 29.50,
                                            top: 89,
                                            child: Text(
                                                'Search',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 506,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 8,
                                            top: 0,
                                            child: Container(
                                                width: 122,
                                                height: 130,
                                                decoration: ShapeDecoration(
                                                    color: const Color(0xFFB3643B),
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                            ),
                                        ),
                                        Positioned(
                                            left: 34,
                                            top: 10,
                                            child: Container(
                                                width: 70,
                                                height: 74,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 11,
                                            top: 85,
                                            child: Text(
                                                'Strategies',
                                                style: TextStyle(
                                                    color: const Color(0xFFF5EDDD),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 668,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 49.50,
                                            top: 9,
                                            child: Container(
                                                width: 39,
                                                height: 76,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 32.50,
                                            top: 90,
                                            child: Text(
                                                'Profile',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ],
                ),
            ),
        ],
    ),
)

Text(
    'Strategy',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'OPERATION RECORD',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.50,
    ),
)
// ---
Text(
    'PUBLIC',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 17,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 0.90,
    ),
)
// ---
Text(
    'EA-EX-8 · Relay Practice',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 54,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'ChaYoon',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '·  Global  ·  Published 2 days ago',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'YouTube',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '0:00 / 3:42',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 19,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Description',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 36,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Start with Myrtle to build DP. Use Texas to cover the first rush, then swap in Amiya for the armored wave. The showcase follows the order of each swap.',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Star',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '24',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Fork',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '1',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Operators Involved',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 29,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Texas',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Myrtle',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Amiya',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Tags',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 29,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '1P Relay',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'No Hit',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Comments',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 38,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '2 comments',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Add a comment…',
    style: TextStyle(
        color: const Color(0xFF6C665C),
        fontSize: 23,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Post',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'MossTactics',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 23,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '1 day ago',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 19,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'The early Myrtle deploy made the first wave much easier.',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'LapplandMain',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 23,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '6 hours ago',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 19,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'I held Texas until the second wave on my run. That still worked.',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Related Strategies',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 38,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'A Very Cool 1P Relay Clear',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'ChaYoon  ·  EA-EX-8  ·  100 stars',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '1P Relay',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 18,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Forks of This Plan',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 38,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '1 public fork',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'EA-EX-8 · Low-Rarity Relay',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'MossTactics  ·  6 stars',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Forked from EA-EX-8 · Relay Practice',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Home',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Planner',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Search',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Strategies',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Profile',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)